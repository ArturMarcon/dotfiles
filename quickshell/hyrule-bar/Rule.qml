import QtQuick

// A thin line fading away from a small diamond, as on the game's area titles.
// In Hallownest it is the menus' filigree line instead: the whole ornament for
// a divider, or the half that leads up to a title for a flank (`flank`).
Item {
    id: rule
    property bool fadeLeft: false   // true: fades toward the left, diamond on the right
    property bool flank: false      // beside a title, rather than a divider on its own
    property color color: Theme.hudText
    readonly property color clear: Qt.rgba(color.r, color.g, color.b, 0)

    implicitWidth: 60
    implicitHeight: 7

    // Hallownest: the filigree line (858x68), or one half of it
    Image {
        visible: Theme.hk
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Math.min(14, width / (rule.flank ? 429 : 858) * 68)
        source: Theme.hk ? Theme.art + "ui/divider.png" : ""
        sourceClipRect: rule.flank ? Qt.rect(rule.fadeLeft ? 0 : 429, 0, 429, 68) : Qt.rect(0, 0, 858, 68)
        fillMode: Image.Stretch
        mipmap: true
        opacity: 0.9
    }

    Rectangle {
        visible: !Theme.hk
        anchors.verticalCenter: parent.verticalCenter
        x: rule.fadeLeft ? 0 : 7
        width: Math.max(0, parent.width - 7)
        height: 1
        opacity: 0.75
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: rule.fadeLeft ? rule.clear : rule.color }
            GradientStop { position: 1.0; color: rule.fadeLeft ? rule.color : rule.clear }
        }
    }

    Rectangle {
        visible: !Theme.hk
        anchors.verticalCenter: parent.verticalCenter
        x: rule.fadeLeft ? parent.width - 6 : 1
        width: 5
        height: 5
        rotation: 45
        color: "transparent"
        border.width: 1
        border.color: rule.color
    }
}
