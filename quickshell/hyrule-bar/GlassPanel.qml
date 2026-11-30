import QtQuick

// Dark glass in a double cream frame, as on the game's pause menu; in
// Hallownest, a black board with the inventory screen's filigree corners.
// Shared by the bar's popups and the desktop widgets.
Item {
    id: glass
    property real radius: 12
    property color fill: Theme.menuFill
    default property alias content: inner.data

    Rectangle {
        anchors.fill: parent
        visible: !Theme.hk
        radius: glass.radius
        color: glass.fill
        border.width: 1
        border.color: Theme.menuBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            radius: glass.radius - 3
            color: "transparent"
            border.width: 1
            border.color: Theme.menuInner
        }
    }

    // Hallownest: black, fading a little at the rim, a filigree scroll in each corner
    Rectangle {
        anchors.fill: parent
        visible: Theme.hk
        radius: 3
        color: "#eb020204"
        border.width: 1
        border.color: "#14ffffff"
    }

    Repeater {
        model: Theme.hk ? 4 : 0

        Image {
            readonly property real size: Math.max(22, Math.min(54, Math.min(glass.width, glass.height) * 0.2))
            width: size
            height: size * 195 / 225
            x: index % 2 === 0 ? 4 : glass.width - width - 4
            y: index < 2 ? 4 : glass.height - height - 4
            source: Theme.art + "ui/corner.png"
            mipmap: true
            smooth: true
            opacity: 0.9
            transform: Scale {
                origin.x: width / 2
                origin.y: height / 2
                xScale: index % 2 === 0 ? 1 : -1
                yScale: index < 2 ? 1 : -1
            }
        }
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
