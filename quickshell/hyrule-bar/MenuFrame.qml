import QtQuick
import QtQuick.Layouts

// Popup body in the style of the game's pause menu: dark glass in a double
// cream frame, with the title set like an area name between fading rules.
// Hallownest sets it like the inventory screen: the title over the header
// scroll, on black with filigree corners.
Item {
    id: frame
    property string title: ""
    property string subtitle: ""
    default property alias content: column.data

    implicitWidth: 260
    implicitHeight: column.implicitHeight + 36

    GlassPanel {
        anchors.fill: parent
    }

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 18
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            visible: frame.title !== "" && !Theme.hk
            spacing: 10

            Rule {
                flank: true
                Layout.fillWidth: true
                fadeLeft: true
            }

            Text {
                text: frame.title
                font.family: Theme.fontDisplay
                font.pixelSize: Theme.fontSizeLarge + 1
                font.bold: true
                font.letterSpacing: 1.5
                color: Theme.hudText
            }

            Rule {
                flank: true
                Layout.fillWidth: true
            }
        }

        Item {
            Layout.fillWidth: true
            visible: frame.title !== "" && Theme.hk
            implicitHeight: hkTitle.implicitHeight + scroll.height - 3

            Text {
                id: hkTitle
                anchors.horizontalCenter: parent.horizontalCenter
                text: frame.title
                font.family: Theme.fontDisplay
                font.pixelSize: Theme.fontSizeLarge + 2
                font.bold: true
                font.letterSpacing: 1
                color: "#ffffff"
            }

            Image {
                id: scroll
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: hkTitle.bottom
                anchors.topMargin: -3
                width: Math.min(parent.width, 200)
                height: width * 71 / 482
                source: Theme.hk ? Theme.art + "ui/header.png" : ""
                mipmap: true
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 6
            visible: frame.subtitle !== ""
            text: frame.subtitle
            font.family: Theme.hk ? Theme.fontBook : Theme.fontDisplay
            font.pixelSize: Theme.hk ? Theme.fontSizeMedium : Theme.fontSizeSmall
            font.italic: true
            color: Theme.hudTextDim
        }
    }
}
