import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell._Window
import Quickshell.Hyprland

// The Sheikah eye (the HUD's soul vessel in Hallownest) opens the Slate menu,
// whose last entry switches between the two themes. Dormant it breathes a faint
// glow; hovered or open it wakes up Sheikah blue, like a shrine switching on.
Item {
    id: launcherRoot
    implicitWidth: eye.implicitWidth + 8
    implicitHeight: Theme.slotSize
    width: implicitWidth
    height: implicitHeight

    property var barWindow: null
    readonly property string lockCmd: "qs -p /home/arturmarcon/.config/quickshell/hyrule-lock/shell.qml &"
    property bool popupOpen: false
    property double lastCloseTime: 0
    readonly property bool awake: popupOpen || hover.hovered

    // Dormant, the glow holds still: anything that keeps changing redraws the
    // whole bar (and Hyprland recomposites it) for as long as it runs. It takes
    // one slow breath when you switch workspaces, then settles again.
    property real dormantGlow: 0.3
    SequentialAnimation {
        id: breath
        NumberAnimation { target: launcherRoot; property: "dormantGlow"; to: 0.7; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { target: launcherRoot; property: "dormantGlow"; to: 0.3; duration: 1300; easing.type: Easing.InOutSine }
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() {
            if (!launcherRoot.awake) breath.restart();
        }
    }

    HyprlandFocusGrab {
        active: launcherRoot.popupOpen
        windows: [ slatePopup ]
        onCleared: {
            launcherRoot.popupOpen = false;
        }
    }

    // The Sheikah eye in Hyrule; in Hallownest the soul vessel from the game's
    // HUD (the Knight's mask if the art isn't set up), its swirl reaching out
    // over the masks that follow
    Item {
        id: eye
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: vessel.visible ? (vessel.width - vessel.height) / 2 : 0
        implicitWidth: vessel.visible ? vessel.height : sheikahEye.implicitWidth
        implicitHeight: sheikahEye.implicitHeight
        readonly property color tint: launcherRoot.awake ? Theme.sheikah : Theme.hudText

        SheikahEye {
            id: sheikahEye
            anchors.centerIn: parent
            visible: !Theme.hk
            size: 20
            color: eye.tint
            Behavior on color { ColorAnimation { duration: Theme.animDurationNormal } }
        }

        Image {
            id: vessel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: Theme.hk && status === Image.Ready
            height: 31
            width: height * 171 / 105
            source: Theme.hk ? Theme.art + "hud/vessel.png" : ""
            mipmap: true
        }

        Glyph {
            anchors.centerIn: parent
            visible: Theme.hk && !vessel.visible
            name: "mask"
            size: 21
            color: eye.tint
        }

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Theme.sheikah
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            shadowBlur: 0.8
            shadowOpacity: launcherRoot.awake ? 1.0 : launcherRoot.dormantGlow
        }
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (Date.now() - launcherRoot.lastCloseTime < 200) return;
            launcherRoot.popupOpen = !launcherRoot.popupOpen;
        }
    }

    PopupWindow {
        id: slatePopup
        visible: launcherRoot.popupOpen
        color: "transparent"
        implicitWidth: 270
        implicitHeight: slateMenu.implicitHeight
        // Anchored to the eye itself, so it follows wherever the bar lays it out
        anchor.item: launcherRoot
        anchor.rect.x: 0
        anchor.rect.y: launcherRoot.height + (Theme.barHeight - launcherRoot.height) / 2 + 4

        onClosed: {
            launcherRoot.lastCloseTime = Date.now();
            launcherRoot.popupOpen = false;
        }

        MenuFrame {
            id: slateMenu
            anchors.fill: parent
            title: Theme.hk ? "Wanderer's Journal" : "Sheikah Slate"
            subtitle: Theme.hk ? "Tools of the vessel" : "Runes & tools"

            Repeater {
                model: Theme.hk ? [
                    { title: "Rest", subtitle: "Sit at the bench (lock)", icon: "bench", art: "hud/knight.png", cmd: launcherRoot.lockCmd, color: Theme.sheikah },
                    { title: "Nail", subtitle: "Open a kitty shell", icon: "terminal", art: "menu/nail.png", cmd: "kitty &", color: Theme.shrineTeal },
                    { title: "Cornifer's Maps", subtitle: "Browse with Dolphin", icon: "folder", art: "items/dir.png", cmd: "dolphin &", color: Theme.amber },
                    { title: "Wayward Compass", subtitle: "Find an application", icon: "search", art: "menu/compass.png", cmd: "wofi --show drun &", color: Theme.leaf },
                    { title: "Lumafly Lantern", subtitle: "Light up a region (screenshot)", icon: "camera", art: "items/image.png", cmd: "~/.config/hypr/screenshot.sh region &", color: Theme.heartLight }
                ] : [
                    { title: "Stasis", subtitle: "Lock the session", icon: "lock", cmd: launcherRoot.lockCmd, color: Theme.sheikah },
                    { title: "Terminal", subtitle: "Open a kitty shell", icon: "terminal", cmd: "kitty &", color: Theme.shrineTeal },
                    { title: "Files", subtitle: "Browse with Dolphin", icon: "folder", cmd: "dolphin &", color: Theme.amber },
                    { title: "Search", subtitle: "Find an application", icon: "search", cmd: "wofi --show drun &", color: Theme.leaf },
                    { title: "Camera", subtitle: "Capture a region", icon: "camera", cmd: "~/.config/hypr/screenshot.sh region &", color: Theme.heartLight }
                ]

                delegate: MenuEntry {
                    title: modelData.title
                    subtitle: modelData.subtitle
                    icon: modelData.icon
                    art: modelData.art || ""
                    accent: modelData.color
                    onActivated: {
                        procExec.command = ["bash", "-c", modelData.cmd];
                        procExec.running = true;
                        launcherRoot.popupOpen = false;
                    }
                }
            }

            Rule {
                Layout.fillWidth: true
                Layout.topMargin: 6
                Layout.bottomMargin: 2
            }

            // Theme switch: the void swallows Hyrule, the Sheikah light brings it back
            MenuEntry {
                title: Theme.hk ? "Return to Hyrule" : "Descend into Hallownest"
                subtitle: Theme.hk ? "Leave the kingdom below" : "Let the void take this land"
                icon: Theme.hk ? "slate" : "mask"
                art: Theme.hk ? "" : "ui/knight-silhouette.png"
                accent: Theme.hk ? "#4fd2ff" : "#f2f4fa"
                onActivated: {
                    launcherRoot.popupOpen = false;
                    ThemeSwitcher.toggle();
                }
            }
        }
    }

    Process {
        id: procExec
    }
}
