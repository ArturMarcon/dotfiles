import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// The veil over one screen during a theme change (see ThemeSwitcher): the
// void, or the Sheikah scanline, with the destination's emblem while covered.
PanelWindow {
    id: veil
    required property var modelData
    screen: modelData

    visible: ThemeSwitcher.running
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hyrule-theme-veil"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    color: "transparent"
    mask: Region {}

    ShaderEffect {
        anchors.fill: parent
        property real progress: ThemeSwitcher.progress
        property real time: ThemeSwitcher.time
        property vector2d resolution: Qt.vector2d(width, height)
        property vector2d origin: Qt.vector2d(veil.modelData.x, veil.modelData.y)
        fragmentShader: Qt.resolvedUrl(ThemeSwitcher.toVoid ? "shaders/void.frag.qsb" : "shaders/sheikah.frag.qsb")
    }

    // While the screen is covered: the game's loading Knight walking in the void
    // (a drawn mask if the art isn't set up), or the Sheikah eye in blue light
    Item {
        id: emblem
        anchors.centerIn: parent
        width: 140
        height: 140
        opacity: ThemeSwitcher.emblem
        scale: 0.85 + 0.15 * ThemeSwitcher.emblem

        LoadingKnight {
            id: walker
            anchors.centerIn: parent
            visible: ThemeSwitcher.toVoid && ready
            width: 120
            height: width * 111 / 105
            running: veil.visible
        }

        Glyph {
            anchors.centerIn: parent
            visible: ThemeSwitcher.toVoid && !walker.ready
            name: "mask"
            size: 110
            fadeColor: false
            color: "#eef1f8"
        }

        SheikahEye {
            anchors.centerIn: parent
            visible: !ThemeSwitcher.toVoid
            size: 100
            color: "#4fd2ff"
        }

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: ThemeSwitcher.toVoid ? "#9fb4e8" : "#4fd2ff"
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            shadowBlur: 1.0
            // the Knight's frames carry their own glow
            shadowOpacity: walker.visible ? 0.5 : 0.9
        }
    }
}
