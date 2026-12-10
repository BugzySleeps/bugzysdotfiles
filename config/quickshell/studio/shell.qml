import QtQuick
import Quickshell

// Studio: the shell for working in Photoshop. A flat grey backdrop, a thin bar (workspace dots, the time)
// quiet toasts, a small launcher (SUPER+R) and a wallpaper picker (SUPER+T). Nothing animates, nothing polls; the clock ticks once a minute. `rice studio` runs it.
ShellRoot {
    Connections {
        target: Quickshell
        function onReloadCompleted() { Quickshell.inhibitReloadPopup() }
    }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Item {
                required property var modelData
                Backdrop { screen: modelData }
                Bar { screen: modelData }
            }
        }
    }
    Toasts {}
    Launcher {}
    WallPicker {}
}
