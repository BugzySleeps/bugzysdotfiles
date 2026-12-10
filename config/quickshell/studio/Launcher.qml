import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// SUPER+R: a small grey box with a search field and up to 8 apps. Type, arrows, Enter; Esc or a click
// outside closes it. Built only while open (a freshly mapped layer is the one that gets the keyboard).
Scope {
    id: root
    property bool open: false

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open = !root.open }
        function show(): void { root.open = true }
        function hide(): void { root.open = false }
        // `open :` is the emoji picker on the other shells; here it just runs hypr-emoji
        function open(mode: string): void {
            if (mode === ":") { root.open = false; Quickshell.execDetached(["sh", "-c", "~/.local/bin/hypr-emoji"]) }
            else root.open = true
        }
    }

    LazyLoader {
        active: root.open
        PanelWindow {
            WlrLayershell.namespace: "studio-launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"

            readonly property var apps: {
                const q = field.text.trim().toLowerCase()
                const all = DesktopEntries.applications.values.filter(a => !a.noDisplay)
                const score = a => {
                    const n = a.name.toLowerCase()
                    if (!q) return 1
                    if (n.startsWith(q)) return 3
                    if (n.includes(q)) return 2
                    const more = [a.genericName, a.comment, ...(a.keywords || [])].join(" ").toLowerCase()
                    return more.includes(q) ? 1 : 0
                }
                return all.map(a => ({ a, s: score(a) })).filter(x => x.s > 0)
                          .sort((x, y) => y.s - x.s || x.a.name.localeCompare(y.a.name))
                          .slice(0, 8).map(x => x.a)
            }
            property int sel: 0
            onAppsChanged: sel = 0

            function launch(app) {
                if (!app) return
                app.execute()
                root.open = false
            }

            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            Rectangle {
                id: box
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.22
                width: 440
                height: col.implicitHeight + 16
                radius: 8
                color: Theme.bar
                border { width: 1; color: Theme.line }
                MouseArea { anchors.fill: parent }       // clicks inside don't close it

                Column {
                    id: col
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
                    spacing: 4

                    Rectangle {
                        width: parent.width
                        height: 36
                        radius: 5
                        color: Theme.card
                        TextInput {
                            id: field
                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.fg
                            selectionColor: Theme.faint
                            font { family: Theme.font; pixelSize: 14 }
                            focus: true
                            Component.onCompleted: forceActiveFocus()
                            Keys.onEscapePressed: root.open = false
                            Keys.onReturnPressed: launch(apps[sel])
                            Keys.onEnterPressed: launch(apps[sel])
                            Keys.onDownPressed: sel = Math.min(sel + 1, apps.length - 1)
                            Keys.onUpPressed: sel = Math.max(sel - 1, 0)
                            Keys.onTabPressed: sel = (sel + 1) % Math.max(apps.length, 1)
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !field.text
                                text: "Search apps"
                                color: Theme.dim
                                font: field.font
                            }
                        }
                    }

                    Repeater {
                        model: apps
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            width: col.width
                            height: 32
                            radius: 5
                            color: index === sel ? Theme.card : "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                                spacing: 10
                                Image {
                                    width: 18; height: 18
                                    sourceSize { width: 36; height: 36 }
                                    anchors.verticalCenter: parent.verticalCenter
                                    source: Quickshell.iconPath(modelData.icon, true)
                                    asynchronous: true
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.name
                                    color: index === sel ? Theme.fg : Theme.dim
                                    font { family: Theme.font; pixelSize: 13 }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: sel = index
                                onClicked: launch(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
