import QtQuick
import qs.Ui

BarWidget {
    id: root
    moduleName: "usein.power"

    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰐥"
        tooltipText: "Power"
        horizontalMargin: 7.5
        onPressed: function (button) {
            if (!root.bar || !root.bar.shell)
                return;
            root.bar.shell.toggle("omarchy.menu", JSON.stringify({
                menu: "system"
            }));
        }
    }
}
