import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

// The notification daemon: small grey cards top-right, gone after a few seconds. No history, no panel.
Scope {
    id: root
    property list<QtObject> shown: []

    NotificationServer {
        bodySupported: true
        actionsSupported: false
        imageSupported: false
        onNotification: n => {
            n.tracked = true
            n.closed.connect(() => root.shown = root.shown.filter(x => x !== n))
            root.shown = [n, ...root.shown].slice(0, 3)
        }
    }

    PanelWindow {
        visible: root.shown.length > 0
        WlrLayershell.namespace: "studio-toasts"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; right: true }
        margins { top: Theme.barHeight + 8; right: 8 }
        implicitWidth: 300
        implicitHeight: col.implicitHeight
        color: "transparent"

        Column {
            id: col
            width: parent.width
            spacing: 6
            Repeater {
                model: root.shown
                delegate: Rectangle {
                    id: card
                    required property var modelData
                    width: col.width
                    height: text.implicitHeight + 20
                    radius: 6
                    color: Theme.card
                    border { width: 1; color: Theme.line }

                    Column {
                        id: text
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
                        spacing: 2
                        Text {
                            width: parent.width
                            text: card.modelData.summary
                            color: Theme.fg
                            elide: Text.ElideRight
                            font { family: Theme.font; pixelSize: 13; weight: Font.Medium }
                        }
                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: card.modelData.body
                            color: Theme.dim
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            font { family: Theme.font; pixelSize: 12 }
                        }
                    }

                    function close() {
                        root.shown = root.shown.filter(x => x !== card.modelData)
                        card.modelData.dismiss()
                    }
                    Timer {
                        running: true
                        interval: card.modelData.expireTimeout > 0 ? Math.min(card.modelData.expireTimeout * 1000, 8000) : 4000
                        onTriggered: card.close()
                    }
                    MouseArea { anchors.fill: parent; onClicked: card.close() }
                }
            }
        }
    }
}
