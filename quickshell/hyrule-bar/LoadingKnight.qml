import QtQuick

// The game's loading icon: the Knight's glowing silhouette, walking in place.
// Shows nothing until the game's art is set up (scripts/hallownest-assets.py);
// `ready` says when it is.
Item {
    id: knight
    property bool running: true
    property int frame: 0
    readonly property bool ready: probe.status === Image.Ready

    implicitWidth: 105
    implicitHeight: 111

    Image {
        id: probe
        visible: false
        source: Theme.art + "ui/loading/00.png"
    }

    // All eight frames stay loaded; only the current one shows
    Repeater {
        model: knight.ready ? 8 : 0

        Image {
            anchors.fill: parent
            visible: index === knight.frame
            source: Theme.art + "ui/loading/0" + index + ".png"
            mipmap: true
        }
    }

    Timer {
        interval: 80
        repeat: true
        running: knight.running && knight.ready && knight.visible
        onTriggered: knight.frame = (knight.frame + 1) % 8
    }
}
