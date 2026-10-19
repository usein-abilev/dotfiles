#!/usr/bin/env python3
"""Super key alone -> app launcher.

Listens to evdev keyboards/pointers, follows hotplug via a udev monitor
(subsystem=input), and opens/toggles the launcher when a Super key is
pressed and released with no other key in between (within SUPER_HOLD_MAX_S).
"""

import evdev
import fcntl
import logging
import os
import select
import signal
import subprocess
import sys
import time

import pyudev

APP_LAUNCHER_CMD = ["rofi", "-show", "drun"]

SUPER_HOLD_MAX_S = 0.4
RETRY_INTERVAL_S = 2.0
SUPER_KEYS = {evdev.ecodes.KEY_LEFTMETA, evdev.ecodes.KEY_RIGHTMETA}

SKIP_NAME_TOKENS = [
    "mouse", "touchpad", "power button", "video bus",
    "hotkey", "tpad", "trackpoint",
]
POINTER_NAME_TOKENS = ["mouse", "touchpad", "trackpoint"]


def setup_logging():
    logging.basicConfig(
        stream=sys.stderr,
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(message)s",
    )


def is_pid_alive(pid):
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def is_candidate(dev):
    try:
        caps = dev.capabilities()
    except OSError:
        return False
    if evdev.ecodes.EV_KEY not in caps:
        return False
    name = dev.name.lower()
    if any(token in name for token in POINTER_NAME_TOKENS):
        return True
    if any(token in name for token in SKIP_NAME_TOKENS):
        return False
    return evdev.ecodes.KEY_A in caps[evdev.ecodes.EV_KEY]


class DeviceTracker:
    """Keeps the set of live evdev devices in sync with the system."""

    def __init__(self):
        self.devices = {}  # path -> evdev.InputDevice
        self.failed_opens = {}

    def scan(self):
        """Add new / drop removed devices.

        Returns a retry deadline (monotonic) if some device nodes could not
        be opened yet, else None.
        """
        self.failed_opens = {}
        candidates = {}
        for path in evdev.list_devices():
            try:
                dev = evdev.InputDevice(path)
            except OSError as exc:
                self.failed_opens[path] = str(exc)
                continue
            if is_candidate(dev):
                candidates[path] = dev
            else:
                dev.close()

        added = []
        for path, dev in candidates.items():
            if path in self.devices:
                dev.close()
                continue
            self.devices[path] = dev
            added.append(dev.name)

        removed = []
        for path in list(self.devices):
            if path not in candidates:
                dev = self.devices.pop(path)
                removed.append(dev.name)
                dev.close()

        if added:
            logging.info("devices added: %s", added)
        if removed:
            logging.info("devices removed: %s", removed)
        if self.failed_opens:
            logging.warning("open failed, will retry: %s", self.failed_opens)

        return time.monotonic() + RETRY_INTERVAL_S if self.failed_opens else None


def main():
    lock_fd = os.open("/tmp/super-launcher.lock", os.O_CREAT | os.O_RDWR)
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        logging.error("another instance is running, exiting")
        sys.exit(0)

    signal.signal(signal.SIGCHLD, signal.SIG_IGN)

    context = pyudev.Context()
    monitor = pyudev.Monitor.from_netlink(context)
    monitor.filter_by(subsystem="input")
    os.set_blocking(monitor.fileno(), False)
    monitor_fd = monitor.fileno()

    tracker = DeviceTracker()
    tracker.scan()
    logging.info(
        "started pid=%d tracking %d devices: %s",
        os.getpid(),
        len(tracker.devices),
        [dev.name for dev in tracker.devices.values()],
    )

    def build_fds():
        fds = {dev.fd: dev for dev in tracker.devices.values()}
        fds[monitor_fd] = monitor
        return fds

    fds = build_fds()

    super_held = False
    super_press_time = 0.0
    other_pressed = False
    launcher_pid = None
    next_retry = None

    while True:
        timeout = None
        if next_retry is not None:
            timeout = max(0.0, next_retry - time.monotonic())
        readable, _, _ = select.select(fds, [], [], timeout)

        rescan = False
        for fd in readable:
            obj = fds.get(fd)
            if obj is None:
                continue

            if obj is monitor:
                try:
                    seen = 0
                    while monitor.poll(0) is not None:
                        seen += 1
                except OSError as exc:
                    logging.warning("udev monitor error (%s), rescanning", exc)
                    rescan = True
                    continue
                if seen:
                    logging.info("udev reported %d input event(s), rescanning", seen)
                    rescan = True
                continue

            try:
                events = list(obj.read())
            except OSError:
                logging.info("device vanished: %s (%s)", obj.name, obj.path)
                tracker.devices.pop(obj.path, None)
                obj.close()
                rescan = True
                continue

            for event in events:
                if event.type != evdev.ecodes.EV_KEY:
                    continue

                if event.code in SUPER_KEYS:
                    if event.value == 1 and not super_held:
                        super_held = True
                        super_press_time = time.monotonic()
                        other_pressed = False
                    elif event.value == 0:
                        held_too_long = (
                            time.monotonic() - super_press_time > SUPER_HOLD_MAX_S
                        )
                        if super_held and not other_pressed and not held_too_long:
                            if launcher_pid is not None and is_pid_alive(launcher_pid):
                                os.kill(launcher_pid, signal.SIGTERM)
                                launcher_pid = None
                            else:
                                proc = subprocess.Popen(
                                    APP_LAUNCHER_CMD,
                                    preexec_fn=lambda: signal.signal(
                                        signal.SIGCHLD, signal.SIG_DFL
                                    ),
                                )
                                launcher_pid = proc.pid
                        super_held = False
                        other_pressed = False
                elif event.value == 1 and super_held:
                    other_pressed = True

        if rescan:
            next_retry = tracker.scan()
            fds = build_fds()
        elif next_retry is not None and time.monotonic() >= next_retry:
            next_retry = tracker.scan()
            fds = build_fds()


if __name__ == "__main__":
    setup_logging()
    logging.info("super-launcher starting pid=%d", os.getpid())
    try:
        main()
    except Exception:
        logging.exception("super-launcher crashed")
        sys.exit(1)
