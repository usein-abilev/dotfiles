import QtQuick
import qs.Ui

BarWidget {
    id: root
    moduleName: "usein.menu-button"

    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: ""
        fontFamily: "omarchy"
        horizontalMargin: 7.5
        onPressed: function (button) {
            if (!root.bar)
                return;
            if (button === Qt.RightButton)
                root.bar.run("xdg-terminal-exec");
            else if (root.bar.shell)
                root.bar.shell.toggle("omarchy.menu", JSON.stringify({
                    menu: "root"
                }));
        }
    }
}
