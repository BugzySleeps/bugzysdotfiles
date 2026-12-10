pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The chosen wallpaper ("" = the flat grey), kept in ~/.local/state/studio/wallpaper.
Singleton {
    id: wall
    readonly property string dir: Quickshell.env("HOME") + "/Pictures/wallpapers"
    readonly property string path: file.loaded ? file.text().trim() : ""

    function set(p) {
        file.setText(p || "")
        if (p) Quickshell.execDetached([Quickshell.env("HOME") + "/.config/rice/rice", "wallcache", p])
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/studio/wallpaper"
        blockLoading: true
        printErrors: false
        property bool loaded: false
        onLoaded: loaded = true
        onLoadFailed: { loaded = true; setText("") }
        onSaved: reload()
    }
}
