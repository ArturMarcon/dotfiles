import QtQuick

// A button prompt's keycap, like the game's round (A) (B) badges (in
// Hallownest, its white LT / RT plates).
Rectangle {
    id: cap
    property string key: ""
    property color ink: Theme.invInk
    property color face: Theme.invCream

    implicitHeight: 22
    implicitWidth: Math.max(implicitHeight, keyText.implicitWidth + 12)
    radius: Theme.hk ? 4 : implicitHeight / 2
    color: Theme.hk ? "#f2f4f8" : ink

    Text {
        id: keyText
        anchors.centerIn: parent
        text: cap.key
        font.family: Theme.hk ? Theme.fontDisplay : Theme.fontUi
        font.pixelSize: 11
        font.bold: true
        color: Theme.hk ? "#05070c" : cap.face
    }
}
