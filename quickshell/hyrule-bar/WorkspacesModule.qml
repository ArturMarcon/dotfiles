import QtQuick
import Quickshell
import Quickshell.Hyprland

// Workspaces as inventory slots, the focused one selected in Sheikah blue (the
// inventory cursor in Hallownest), followed by the active window's title.
Row {
    id: workspacesRoot
    spacing: 12
    height: Theme.slotSize

    // Set by the bar so the title never runs into the clock
    property real titleMaxWidth: 260
    readonly property bool showTitle: titleMaxWidth >= 60
    readonly property real fixedWidth: slotsRow.width + spacing

    Row {
        id: slotsRow
        spacing: 7
        height: Theme.slotSize

        Repeater {
            model: Hyprland.workspaces

            delegate: ItemSlot {
                id: slot
                active: modelData.focused

                Text {
                    anchors.centerIn: parent
                    text: modelData.id > 0 ? modelData.id.toString() : "✧"
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.hk ? Theme.fontSizeLarge : Theme.fontSizeMedium
                    font.bold: true
                    color: slot.active ? "#ffffff" : (modelData.active || slot.hovered ? Theme.hudText : Theme.hudTextDim)
                    Behavior on color { ColorAnimation { duration: Theme.animDurationFast } }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + modelData.id + " })")
                }
            }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: workspacesRoot.showTitle
        width: Math.min(workspacesRoot.titleMaxWidth, implicitWidth)
        text: (Hyprland.activeToplevel && Hyprland.activeToplevel.title) ? Hyprland.activeToplevel.title
            : (Theme.hk ? "Wandering Hallownest" : "Wandering the wilds")
        font.family: Theme.hk ? Theme.fontBook : Theme.fontDisplay
        font.pixelSize: Theme.hk ? Theme.fontSizeLarge : Theme.fontSizeMedium
        font.italic: true
        color: Theme.hudTextDim
        elide: Text.ElideRight
    }
}
