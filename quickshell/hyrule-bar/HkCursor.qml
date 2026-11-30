import QtQuick

// The Hallownest inventory's selection cursor: a filigree hook at each corner
// of its parent, `spread` px outside it. Shows nothing until the game's art is
// set up (scripts/hallownest-assets.py); `ready` says when it is.
Item {
    id: cursor
    property real spread: 4
    property real hook: 10
    readonly property bool ready: art.status === Image.Ready

    anchors.centerIn: parent
    width: parent ? parent.width + 2 * spread : 0
    height: parent ? parent.height + 2 * spread : 0

    Image {
        id: art
        visible: false
        source: Theme.hk ? Theme.art + "ui/cursor.png" : ""
    }

    Repeater {
        model: cursor.ready ? 4 : 0

        Image {
            id: corner
            width: cursor.hook
            height: cursor.hook * 50 / 51
            x: index % 2 === 0 ? 0 : cursor.width - width
            y: index < 2 ? 0 : cursor.height - height
            source: art.source
            mipmap: true
            transform: Scale {
                origin.x: corner.width / 2
                origin.y: corner.height / 2
                xScale: index % 2 === 0 ? 1 : -1
                yScale: index < 2 ? 1 : -1
            }
        }
    }
}
