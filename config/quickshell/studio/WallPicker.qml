import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// SUPER+T: a grey box of small thumbnails from ~/Pictures/wallpapers, the flat grey first. Click, or
// arrows + Enter; Esc or a click outside closes it. Built only while open, thumbnails decoded small.
Scope {
    id: root
    property bool open: false

    IpcHandler {
        target: "wall"
        function toggle(): void { root.open = !root.open }
        function show(): void { root.open = true }
        function hide(): void { root.open = false }
        function set(path: string): void { Wall.set(path) }
    }

    LazyLoader {
        active: root.open
        PanelWindow {
            id: win
            WlrLayershell.namespace: "studio-wallpicker"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"

            readonly property int cols: 4
            readonly property int tw: 168
            readonly property int th: 95
            property int sel: 0

            FolderListModel {
                id: files
                folder: "file://" + Wall.dir
                nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.JPG", "*.PNG"]
                showDirs: false
                sortField: FolderListModel.Name
                onStatusChanged: if (status === FolderListModel.Ready) {
                    for (let i = 0; i < count; i++)
                        if (get(i, "filePath") === Wall.path) { win.sel = i + 1; break }
                }
            }
            readonly property int total: files.count + 1      // + the flat grey
            function pathAt(i) { return i === 0 ? "" : files.get(i - 1, "filePath") }
            function pick(i) { Wall.set(pathAt(i)); root.open = false }

            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            Rectangle {
                id: box
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.18
                width: grid.width + 16
                height: Math.min(grid.contentHeight, (win.th + 8) * 4) + title.height + 24
                radius: 0
                color: Theme.bar
                border { width: 1; color: Theme.line }
                MouseArea { anchors.fill: parent }      // clicks inside don't close it

                Text {
                    id: title
                    x: 10; y: 8
                    text: "Wallpaper"
                    color: Theme.dim
                    font { family: Theme.font; pixelSize: 12 }
                }

                GridView {
                    id: grid
                    x: 8; y: title.y + title.height + 8
                    width: win.cols * cellWidth
                    height: parent.height - y - 8
                    cellWidth: win.tw + 8
                    cellHeight: win.th + 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.total
                    currentIndex: win.sel
                    focus: true
                    highlightFollowsCurrentItem: false
                    Component.onCompleted: forceActiveFocus()
                    Keys.onEscapePressed: root.open = false
                    Keys.onReturnPressed: win.pick(win.sel)
                    Keys.onEnterPressed: win.pick(win.sel)
                    Keys.onRightPressed: win.sel = Math.min(win.sel + 1, win.total - 1)
                    Keys.onLeftPressed: win.sel = Math.max(win.sel - 1, 0)
                    Keys.onDownPressed: win.sel = Math.min(win.sel + win.cols, win.total - 1)
                    Keys.onUpPressed: win.sel = Math.max(win.sel - win.cols, 0)
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)

                    delegate: Item {
                        required property int index
                        readonly property string path: win.pathAt(index)
                        readonly property bool current: path === Wall.path
                        width: win.tw + 8; height: win.th + 8
                        Rectangle {        // the frame: light when selected, faint when it's the one in use
                            x: 3; y: 3
                            width: win.tw + 2; height: win.th + 2
                            color: "transparent"
                            border.width: 1
                            border.color: index === win.sel ? Theme.fg : parent.current ? Theme.dim : Theme.line
                        }
                        Rectangle {
                            x: 4; y: 4; width: win.tw; height: win.th
                            color: Theme.backdrop
                            Image {
                                anchors.fill: parent
                                visible: parent.parent.path !== ""
                                // rice's cached thumbnail, the original only if there isn't one
                                property bool thumbFailed: false
                                readonly property string p: parent.parent.path
                                source: !p ? "" : "file://" + (thumbFailed ? p : Quickshell.env("HOME") + "/.cache/rice/walls/" + Qt.md5(p) + "-thumb.jpg")
                                onStatusChanged: if (status === Image.Error && !thumbFailed) thumbFailed = true
                                sourceSize { width: win.tw * 2; height: win.th * 2 }
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                            }
                            Text {
                                visible: parent.parent.path === ""
                                anchors.centerIn: parent
                                text: "Flat grey"
                                color: Theme.dim
                                font { family: Theme.font; pixelSize: 12 }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: win.sel = index
                            onClicked: win.pick(index)
                        }
                    }
                }
            }
        }
    }
}
