import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell._Window
import Quickshell.Hyprland

// Power in an inventory slot; opens the Rest menu.
Item {
    id: powerRoot
    implicitWidth: Theme.slotSize
    implicitHeight: Theme.slotSize
    width: implicitWidth
    height: implicitHeight

    property var barWindow: null
    readonly property string lockCmd: "qs -p /home/arturmarcon/.config/quickshell/hyrule-lock/shell.qml || loginctl lock-session &"
    property bool popupOpen: false
    property double lastCloseTime: 0

    HyprlandFocusGrab {
        active: powerRoot.popupOpen
        windows: [ powerPopup ]
        onCleared: {
            powerRoot.popupOpen = false;
        }
    }

    ItemSlot {
        id: slot
        anchors.fill: parent
        active: powerRoot.popupOpen

        Glyph {
            anchors.centerIn: parent
            name: "power"
            size: 14
            color: slot.hovered || powerRoot.popupOpen ? Theme.heartLight : Theme.hudText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (Date.now() - powerRoot.lastCloseTime < 200) return;
                powerRoot.popupOpen = !powerRoot.popupOpen;
            }
        }
    }

    PopupWindow {
        id: powerPopup
        visible: powerRoot.popupOpen
        color: "transparent"
        implicitWidth: 260
        implicitHeight: restMenu.implicitHeight
        anchor.item: powerRoot
        anchor.rect.x: powerRoot.width - 260
        anchor.rect.y: powerRoot.height + (Theme.barHeight - powerRoot.height) / 2 + 4

        onClosed: {
            powerRoot.lastCloseTime = Date.now();
            powerRoot.popupOpen = false;
        }

        MenuFrame {
            id: restMenu
            anchors.fill: parent
            title: Theme.hk ? "Bench" : "Rest"
            subtitle: "Session & power"

            Repeater {
                model: Theme.hk ? [
                    { title: "Rest", subtitle: "Lock the session", icon: "bench", art: "hud/knight.png", cmd: powerRoot.lockCmd, color: Theme.sheikah },
                    { title: "Dream", subtitle: "Suspend", icon: "moon", art: "menu/dream.png", cmd: "systemctl suspend &", color: Theme.amber },
                    { title: "Rise Again", subtitle: "Reboot", icon: "restore", art: "menu/kingsoul.png", cmd: "systemctl reboot &", color: Theme.heartLight },
                    { title: "Embrace the Void", subtitle: "Power off", icon: "power", art: "menu/void-heart.png", cmd: "systemctl poweroff &", color: Theme.crimson }
                ] : [
                    { title: "Stasis", subtitle: "Lock the session", icon: "lock", cmd: powerRoot.lockCmd, color: Theme.sheikah },
                    { title: "Rest by the Fire", subtitle: "Suspend", icon: "campfire", cmd: "systemctl suspend &", color: Theme.amber },
                    { title: "Blood Moon", subtitle: "Reboot", icon: "blood-moon", cmd: "systemctl reboot &", color: Theme.heartLight },
                    { title: "Depart", subtitle: "Power off", icon: "power", cmd: "systemctl poweroff &", color: Theme.crimson }
                ]

                delegate: MenuEntry {
                    title: modelData.title
                    subtitle: modelData.subtitle
                    icon: modelData.icon
                    art: modelData.art || ""
                    accent: modelData.color
                    onActivated: {
                        procPower.command = ["bash", "-c", modelData.cmd];
                        procPower.running = true;
                        powerRoot.popupOpen = false;
                    }
                }
            }
        }
    }

    Process {
        id: procPower
    }
}
