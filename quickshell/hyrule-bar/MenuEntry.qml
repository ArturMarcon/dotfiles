import QtQuick
import QtQuick.Layouts

// One row in a popup menu (launcher & power). Hovering highlights it the way
// the game marks the selected menu option: a glowing band with a blue pointer,
// or in Hallownest the main menu's fleur pointers on either side of the title.
Item {
    id: entry
    property string title: ""
    property string subtitle: ""
    property string icon: ""
    // A sprite under Theme.art (the Hallownest art) to show instead of the glyph
    property string art: ""
    property color accent: Theme.hudText
    signal activated()

    readonly property bool selected: area.containsMouse
    readonly property color cream: Theme.hudText

    Layout.fillWidth: true
    implicitHeight: 42

    // Selection band
    Item {
        anchors.fill: parent
        visible: !Theme.hk
        opacity: entry.selected ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.02) }
                GradientStop { position: 0.3; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.14) }
                GradientStop { position: 1.0; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.0) }
            }
        }

        Repeater {
            model: [0, 1]

            Rectangle {
                y: modelData === 0 ? 0 : entry.height - 1
                width: entry.width
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.0) }
                    GradientStop { position: 0.35; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.55) }
                    GradientStop { position: 1.0; color: Qt.rgba(entry.cream.r, entry.cream.g, entry.cream.b, 0.0) }
                }
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 10
        spacing: 10

        Glyph {
            visible: !Theme.hk
            name: "play"
            size: 9
            color: Theme.sheikah
            opacity: entry.selected ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
        }

        Item {
            // In Hyrule's menus a sprite keeps the glyphs' width, so the titles line up
            implicitWidth: artImage.visible && Theme.hk ? 30 : iconGlyph.implicitWidth
            implicitHeight: artImage.visible ? 30 : iconGlyph.implicitHeight

            Glyph {
                id: iconGlyph
                anchors.centerIn: parent
                visible: !artImage.visible
                name: entry.icon
                size: 17
                color: entry.selected ? entry.accent : Theme.hudTextDim
            }

            Image {
                id: artImage
                anchors.centerIn: parent
                visible: entry.art !== "" && status === Image.Ready
                // the nail stands upright; lay it across like a held blade
                readonly property bool upright: sourceSize.height > 2 * sourceSize.width
                width: upright ? 36 : (Theme.hk ? 30 : 26)
                height: width
                rotation: upright ? 45 : 0
                source: entry.art !== "" ? Theme.art + entry.art : ""
                fillMode: Image.PreserveAspectFit
                mipmap: true
                opacity: entry.selected ? 1 : 0.9
                scale: entry.selected ? 1.08 : 1
                Behavior on scale { NumberAnimation { duration: Theme.animDurationFast } }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Item {
                Layout.fillWidth: true
                implicitHeight: titleText.implicitHeight

                Text {
                    id: titleText
                    x: Theme.hk ? 19 : 0
                    width: Math.min(implicitWidth, parent.width - x)
                    text: entry.title
                    elide: Text.ElideRight
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeMedium
                    font.bold: true
                    color: Theme.hk && entry.selected ? "#ffffff" : Theme.hudText
                }

                // Hallownest: the fleur pointers either side of the selected title
                Repeater {
                    model: Theme.hk ? 2 : 0

                    Image {
                        anchors.verticalCenter: titleText.verticalCenter
                        x: index === 0 ? 0 : titleText.x + titleText.width + 4
                        height: 13
                        width: height * 79 / 66
                        source: Theme.art + "ui/pointer.png"
                        mipmap: true
                        mirror: index === 1
                        opacity: entry.selected ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                leftPadding: Theme.hk ? 19 : 0
                text: entry.subtitle
                font.family: Theme.hk ? Theme.fontBook : Theme.fontUi
                font.pixelSize: Theme.hk ? 12 : 10
                font.italic: Theme.hk
                color: Theme.hudTextDim
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: entry.activated()
    }
}
