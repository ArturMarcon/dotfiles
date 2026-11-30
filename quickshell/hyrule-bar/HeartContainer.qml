import QtQuick

// A single heart container. `fill` runs 0..1 and drains like a pie, one
// quarter at a time, emptying from the right like the row of hearts does.
// In Hallownest it is an ancient mask instead, wearing away from the top: the
// game's own sprites when they're set up (scripts/hallownest-assets.py), else
// drawn.
Canvas {
    id: heart
    property real fill: 1.0
    property bool pulsing: false

    implicitWidth: 15
    implicitHeight: 14
    width: implicitWidth
    height: implicitHeight

    Behavior on fill { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
    onFillChanged: requestPaint()

    // Low-health throb on the last heart standing
    SequentialAnimation on scale {
        running: heart.pulsing
        loops: Animation.Infinite
        NumberAnimation { to: 1.25; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { to: 1.0; duration: 380; easing.type: Easing.InQuad }
        PauseAnimation { duration: 300 }
    }
    onPulsingChanged: if (!pulsing) scale = 1.0

    Connections {
        target: Theme
        function onHkChanged() { heart.requestPaint(); }
    }

    readonly property bool sprites: Theme.hk && fullMask.status === Image.Ready
    onSpritesChanged: requestPaint()

    // The empty slot, then what's left of the mask from the chin up
    Image {
        anchors.fill: parent
        visible: heart.sprites
        source: Theme.hk ? Theme.art + "hud/mask-empty.png" : ""
        fillMode: Image.PreserveAspectFit
        mipmap: true
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: parent.height * heart.fill
        clip: true
        visible: heart.sprites

        Image {
            id: fullMask
            y: parent.height - heart.height
            width: heart.width
            height: heart.height
            source: Theme.hk ? Theme.art + "hud/mask.png" : ""
            fillMode: Image.PreserveAspectFit
            mipmap: true
        }
    }

    // An ancient mask: a rounded dome narrowing to the chin
    function traceMask(ctx) {
        var w = width, h = height;
        ctx.beginPath();
        ctx.moveTo(w * 0.5, h * 0.97);
        ctx.bezierCurveTo(w * 0.3, h * 0.9, w * 0.13, h * 0.68, w * 0.13, h * 0.44);
        ctx.bezierCurveTo(w * 0.13, h * 0.19, w * 0.3, h * 0.03, w * 0.5, h * 0.03);
        ctx.bezierCurveTo(w * 0.7, h * 0.03, w * 0.87, h * 0.19, w * 0.87, h * 0.44);
        ctx.bezierCurveTo(w * 0.87, h * 0.68, w * 0.7, h * 0.9, w * 0.5, h * 0.97);
        ctx.closePath();
    }

    function paintMask(ctx) {
        traceMask(ctx);
        ctx.fillStyle = Theme.heartEmpty;
        ctx.fill();

        // What's left of the mask, from the chin up
        if (fill > 0.005) {
            ctx.save();
            ctx.beginPath();
            ctx.rect(0, height * (1 - fill), width, height * fill);
            ctx.clip();
            traceMask(ctx);
            ctx.fillStyle = Theme.heartRed;
            ctx.fill();
            ctx.fillStyle = Theme.heartRim;
            [0.36, 0.64].forEach(x => {
                ctx.beginPath();
                ctx.ellipse(width * (x - 0.1), height * 0.34, width * 0.2, height * 0.36);
                ctx.fill();
            });
            ctx.restore();
        }

        traceMask(ctx);
        ctx.lineWidth = 1;
        ctx.strokeStyle = fill > 0.995 ? Qt.rgba(0, 0, 0, 0.6) : Theme.heartEmptyRim;
        ctx.stroke();
    }

    function trace(ctx) {
        var w = width, h = height;
        ctx.beginPath();
        ctx.moveTo(w * 0.5, h * 0.93);
        ctx.bezierCurveTo(w * 0.36, h * 0.82, w * 0.05, h * 0.6, w * 0.05, h * 0.33);
        ctx.bezierCurveTo(w * 0.05, h * 0.15, w * 0.17, h * 0.06, w * 0.29, h * 0.06);
        ctx.bezierCurveTo(w * 0.39, h * 0.06, w * 0.46, h * 0.12, w * 0.5, h * 0.21);
        ctx.bezierCurveTo(w * 0.54, h * 0.12, w * 0.61, h * 0.06, w * 0.71, h * 0.06);
        ctx.bezierCurveTo(w * 0.83, h * 0.06, w * 0.95, h * 0.15, w * 0.95, h * 0.33);
        ctx.bezierCurveTo(w * 0.95, h * 0.6, w * 0.64, h * 0.82, w * 0.5, h * 0.93);
        ctx.closePath();
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (sprites)
            return;
        if (Theme.hk) {
            paintMask(ctx);
            return;
        }

        // Empty container
        trace(ctx);
        ctx.fillStyle = Theme.heartEmpty;
        ctx.fill();

        // Remaining quarters as a pie wedge clipped to the heart
        if (fill > 0.005) {
            var cx = width / 2, cy = height / 2;
            ctx.save();
            ctx.beginPath();
            ctx.moveTo(cx, cy);
            ctx.arc(cx, cy, width, -Math.PI / 2, -Math.PI / 2 - fill * Math.PI * 2, true);
            ctx.closePath();
            ctx.clip();

            trace(ctx);
            var grad = ctx.createLinearGradient(0, 0, 0, height);
            grad.addColorStop(0, Theme.heartLight);
            grad.addColorStop(0.55, Theme.heartRed);
            ctx.fillStyle = grad;
            ctx.fill();

            ctx.beginPath();
            ctx.ellipse(width * 0.17, height * 0.17, width * 0.2, height * 0.16);
            ctx.fillStyle = Qt.rgba(1, 1, 1, 0.55);
            ctx.fill();
            ctx.restore();
        }

        trace(ctx);
        ctx.lineWidth = 1;
        ctx.strokeStyle = fill > 0.005 ? Theme.heartRim : Theme.heartEmptyRim;
        ctx.stroke();
    }
}
