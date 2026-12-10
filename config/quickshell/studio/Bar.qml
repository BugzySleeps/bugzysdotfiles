import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// A thin bar: workspace dots on the left, the time on the right. That's all.
PanelWindow {
    id: bar
    WlrLayershell.namespace: "studio-bar"
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.bar

    readonly property var monitor: Hyprland.monitorFor(screen)

    Rectangle {           // hairline under the bar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Theme.line
    }

    Row {
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 8
        Repeater {
            model: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === bar.monitor)
            delegate: Rectangle {
                required property var modelData
                readonly property bool on: modelData.active
                width: on ? 16 : 6
                height: 6
                radius: 3
                color: on ? Theme.fg : Theme.faint
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: modelData.activate()
                }
            }
        }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 10
        Text {
            text: Qt.formatDate(clock.date, "ddd d")
            color: Theme.dim
            font { family: Theme.font; pixelSize: 12 }
        }
        Text {
            text: Qt.formatTime(clock.date, "h:mm ap")
            color: Theme.fg
            font { family: Theme.font; pixelSize: 12; weight: Font.Medium }
        }
    }
}
