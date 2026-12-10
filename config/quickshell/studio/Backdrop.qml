import QtQuick
import Quickshell
import Quickshell.Wayland

// The wallpaper: the flat neutral grey, or the picture picked with SUPER+T. Drawn once, never animated.
PanelWindow {
    id: win
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "studio-backdrop"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.backdrop

    Image {
        anchors.fill: parent
        visible: Wall.path !== "" && status === Image.Ready
        // rice's screen-sized copy (~/.cache/rice/walls); the original (and a request to make the copy) if missing
        property string failedFor: ""
        source: !Wall.path ? "" : "file://" + (failedFor === Wall.path ? Wall.path
                : Quickshell.env("HOME") + "/.cache/rice/walls/" + Qt.md5(Wall.path) + "-screen.jpg")
        onStatusChanged: if (status === Image.Error && Wall.path && failedFor !== Wall.path) {
            failedFor = Wall.path
            Quickshell.execDetached([Quickshell.env("HOME") + "/.config/rice/rice", "wallcache", Wall.path])
        }
        sourceSize { width: win.width; height: win.height }   // decoded at screen size, no bigger
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
    }
}
