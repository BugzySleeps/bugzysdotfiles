pragma Singleton
import QtQuick
import Quickshell

// Neutral greys only, so nothing on screen pulls how a colour reads in Photoshop.
Singleton {
    readonly property color backdrop: "#262626"
    readonly property color bar: "#1e1e1e"
    readonly property color line: "#2c2c2c"
    readonly property color card: "#2a2a2a"
    readonly property color fg: "#d4d4d4"
    readonly property color dim: "#6e6e6e"
    readonly property color faint: "#444444"
    readonly property string font: "Google Sans Flex"
    readonly property int barHeight: 26
}
