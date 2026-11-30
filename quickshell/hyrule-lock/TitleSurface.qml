import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import QtQuick.Particles
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "."

// The Hallownest lock screen, after the game's title screen: the time glows
// between filigree where the logo would be, the menu under it carries the
// fleur pointers, masks count the attempts left (bottom-left) and the Knight
// sits bottom-right, all in the blue depths of the title screen with a column
// of light rising from below and motes of soul drifting through it. Same
// `lock` as LockSurface; LockScreen.qml picks one by theme.
Item {
    id: surface
    property var lock: null

    readonly property bool portrait: height > width
    readonly property real ui: Math.max(0.7, Math.min(width, height) / 1080)
    readonly property bool resting: lock !== null && lock.lockoutRemaining > 0
    readonly property color pale: "#eef1f6"

    // Continue takes the password; the power entries want a second press, so a
    // stray Enter can't switch the machine off
    readonly property var entries: [
        { label: "Continue", cmd: [], confirm: "" },
        { label: "Dream", cmd: ["systemctl", "suspend"], confirm: "Press again to sleep." },
        { label: "Restart", cmd: ["systemctl", "reboot"], confirm: "Press again to restart." },
        { label: "Quit Game", cmd: ["systemctl", "poweroff"], confirm: "Press again to power off." }
    ]
    property int selected: 0
    property int armed: -1

    function select(i) {
        i = (i + entries.length) % entries.length;
        if (i === selected) return;
        selected = i;
        armed = -1;
        pointerUnfurl.restart();
    }

    function activate(i) {
        if (!lock || lock.unlocking) return;
        if (i === 0) {
            if (lock.buffer.length > 0) lock.submit();
            else input.forceActiveFocus();
            return;
        }
        if (armed !== i) {
            armed = i;
            disarm.restart();
            return;
        }
        armed = -1;
        power.exec(entries[i].cmd);
    }

    Process {
        id: power
    }

    Timer {
        id: disarm
        interval: 3500
        onTriggered: surface.armed = -1
    }

    readonly property string message: {
        if (!lock) return "";
        if (lock.unlocking) return "You rise from the bench. Hallownest awaits.";
        if (resting) {
            var s = lock.lockoutRemaining;
            return "Your masks are shattered. Rest, and try again in "
                + Math.floor(s / 60) + ":" + (s % 60).toString().padStart(2, '0') + ".";
        }
        if (armed > 0) return entries[armed].confirm;
        if (lock.failed) {
            var left = lock.heartsShown;
            return "That's not it. A mask cracks — " + left + (left === 1 ? " mask" : " masks") + " left.";
        }
        if (selected === 0 && lock.buffer.length === 0) return "Type your password to continue.";
        return "";
    }

    // The game's version sits under the icons; here it's the kernel's
    FileView {
        id: osRelease
        path: "/proc/sys/kernel/osrelease"
        blockLoading: true
        printErrors: false
    }

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && battery.isPresent
    readonly property bool charging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)

    // ---------------------------------------------------------------------
    // Backdrop: navy depths, the light rising from below (shaders/title.frag)
    // ---------------------------------------------------------------------
    ShaderEffect {
        id: backdrop
        anchors.fill: parent
        property real time: 0
        property vector2d resolution: Qt.vector2d(width, height)
        fragmentShader: Qt.resolvedUrl("shaders/title.frag.qsb")

        FrameAnimation {
            running: true
            onTriggered: backdrop.time += frameTime
        }
    }

    ParticleSystem {
        id: particles
        anchors.fill: parent
    }

    // Motes of soul drifting up through the light: small bright ones, and big
    // soft ones out of focus
    ImageParticle {
        system: particles
        groups: ["motes"]
        source: "qrc:///particleresources/glowdot.png"
        color: "#79c2ff"
        colorVariation: 0.08
        alpha: 0.75
        alphaVariation: 0.3
        entryEffect: ImageParticle.Fade
    }

    ImageParticle {
        system: particles
        groups: ["bokeh"]
        source: "qrc:///particleresources/fuzzydot.png"
        color: "#4f9fe6"
        alpha: 0.28
        alphaVariation: 0.15
        entryEffect: ImageParticle.Fade
    }

    // Fixed rates: changing one after start (say, as the surface learns its size)
    // leaves the particles added for it uncoloured, as white dots
    Emitter {
        system: particles
        group: "motes"
        anchors.fill: parent
        emitRate: 4.5
        lifeSpan: 12000
        lifeSpanVariation: 4000
        startTime: 12000
        size: 9 * surface.ui
        sizeVariation: 6 * surface.ui
        velocity: AngleDirection {
            angle: 270
            angleVariation: 40
            magnitude: 11 * surface.ui
            magnitudeVariation: 7 * surface.ui
        }
    }

    Emitter {
        system: particles
        group: "bokeh"
        anchors.fill: parent
        emitRate: 1.3
        lifeSpan: 14000
        lifeSpanVariation: 4000
        startTime: 14000
        size: 40 * surface.ui
        sizeVariation: 18 * surface.ui
        velocity: AngleDirection {
            angle: 270
            angleVariation: 50
            magnitude: 7 * surface.ui
            magnitudeVariation: 4 * surface.ui
        }
    }

    Wander {
        system: particles
        groups: ["motes", "bokeh"]
        xVariance: 24 * surface.ui
        pace: 12 * surface.ui
    }

    // ---------------------------------------------------------------------
    // The time where the logo would be: swirls above, the crest below, glowing
    // ---------------------------------------------------------------------
    property real glow: 0.6
    SequentialAnimation on glow {
        loops: Animation.Infinite
        NumberAnimation { to: 0.85; duration: 3200; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0.6; duration: 3200; easing.type: Easing.InOutSine }
    }

    Item {
        id: shakeLayer
        anchors.fill: parent
        transform: Translate { id: shakeNudge }

        Column {
            id: logo
            anchors.horizontalCenter: parent.horizontalCenter
            y: surface.height * (surface.portrait ? 0.15 : 0.09)
            opacity: 0
            scale: 0.95

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#ffffff"
                shadowBlur: 1.0
                blurMax: 48
                shadowOpacity: surface.glow
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
            }

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 600 * surface.ui
                height: width * 70 / 520
                source: Theme.art + "ui/crest-low.png"
                mipmap: true
            }

            // Cinzel's line box is tall; trim it so the crests hug the numerals
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: clock.implicitWidth
                height: clock.font.pixelSize * 0.86

                Text {
                    id: clock
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: clock.font.pixelSize * 0.04
                    text: surface.lock ? surface.lock.timeStr : ""
                    font.family: Theme.fontDisplay
                    font.pixelSize: 176 * surface.ui
                    font.weight: Font.Medium
                    font.letterSpacing: 4 * surface.ui
                    color: "#ffffff"
                }
            }

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 620 * surface.ui
                height: width * 114 / 422
                source: Theme.art + "ui/crest-pause.png"
                mipmap: true
            }
        }

        Text {
            id: dateLine
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: 18 * surface.ui
            text: surface.lock ? surface.lock.dateStr : ""
            font.family: Theme.fontDisplay
            font.pixelSize: 20 * surface.ui
            font.letterSpacing: 5 * surface.ui
            color: "#b8d0e8"
            opacity: logo.opacity
        }

        // -----------------------------------------------------------------
        // The menu
        // -----------------------------------------------------------------
        Column {
            id: menu
            anchors.horizontalCenter: parent.horizontalCenter
            // Where the title screen has it, but never up against the date
            y: Math.max(surface.height * (surface.portrait ? 0.45 : 0.58),
                        logo.y + logo.height + dateLine.anchors.topMargin + dateLine.height + 56 * surface.ui)
            spacing: 6 * surface.ui
            opacity: 0

            Repeater {
                id: menuRepeater
                model: surface.entries

                Item {
                    id: row
                    readonly property bool current: index === surface.selected
                    readonly property bool typing: index === 0 && surface.lock !== null
                        && (surface.lock.buffer.length > 0 || surface.lock.authenticating)
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(label.implicitWidth, typing ? dots.width : 0, 60 * surface.ui)
                    height: 54 * surface.ui

                    Text {
                        id: label
                        anchors.centerIn: parent
                        visible: !row.typing
                        text: index === 0 && surface.resting ? "Resting" : modelData.label
                        font.family: Theme.fontDisplay
                        font.pixelSize: 33 * surface.ui
                        font.letterSpacing: 1 * surface.ui
                        color: row.current ? "#ffffff" : "#d4e4f4"
                        opacity: (index === 0 && surface.resting) ? 0.5 : (row.current ? 1 : 0.85)
                    }

                    // The password, as drops of soul
                    Row {
                        id: dots
                        anchors.centerIn: parent
                        visible: row.typing
                        spacing: 10 * surface.ui

                        SequentialAnimation on opacity {
                            running: surface.lock !== null && surface.lock.authenticating
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.35; duration: 380; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 380; easing.type: Easing.InOutSine }
                            onStopped: dots.opacity = 1
                        }

                        Repeater {
                            model: surface.lock ? Math.min(surface.lock.buffer.length, 24) : 0

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12 * surface.ui
                                height: width
                                radius: width / 2
                                color: "#ffffff"

                                layer.enabled: true
                                layer.effect: MultiEffect {
                                    shadowEnabled: true
                                    shadowColor: "#ffffff"
                                    shadowBlur: 0.6
                                    shadowOpacity: 0.8
                                    shadowHorizontalOffset: 0
                                    shadowVerticalOffset: 0
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.leftMargin: -50 * surface.ui
                        anchors.rightMargin: -50 * surface.ui
                        hoverEnabled: true
                        onEntered: surface.select(index)
                        onClicked: surface.activate(index)
                    }
                }
            }
        }

        // The fleur pointers either side of the selected entry, unfurling each
        // time the selection moves, like the title screen's
        property int pointerFrame: 10
        readonly property Item currentRow: menuRepeater.count > surface.selected ? menuRepeater.itemAt(surface.selected) : null
        readonly property string pointerSource: Theme.art + "ui/pointer-anim/"
            + (shakeLayer.pointerFrame < 10 ? "0" : "") + shakeLayer.pointerFrame + ".png"

        NumberAnimation {
            id: pointerUnfurl
            target: shakeLayer
            property: "pointerFrame"
            from: 0
            to: 10
            duration: 380
        }

        // Every frame loaded up front, so the first unfurl doesn't flicker
        Repeater {
            model: 11
            Image {
                visible: false
                source: Theme.art + "ui/pointer-anim/" + (index < 10 ? "0" : "") + index + ".png"
            }
        }

        Repeater {
            model: 2

            Image {
                readonly property Item rowItem: shakeLayer.currentRow
                width: 46 * surface.ui
                height: width * 72 / 99
                x: rowItem ? (index === 0 ? menu.x + rowItem.x - width - 22 * surface.ui
                                          : menu.x + rowItem.x + rowItem.width + 22 * surface.ui) : 0
                y: rowItem ? menu.y + rowItem.y + (rowItem.height - height) / 2 : 0
                visible: rowItem !== null
                opacity: menu.opacity
                source: shakeLayer.pointerSource
                mirror: index === 1
                mipmap: true
            }
        }

        // What the game would say
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: menu.bottom
            anchors.topMargin: 22 * surface.ui
            width: Math.min(implicitWidth, surface.width - 80 * surface.ui)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: surface.message
            font.family: Theme.fontBook
            font.pixelSize: 23 * surface.ui
            font.italic: true
            color: surface.lock && (surface.lock.failed || surface.resting) ? "#ffffff" : "#a9c4de"
            opacity: menu.opacity
            Behavior on color { ColorAnimation { duration: Theme.animDurationNormal } }
        }
    }

    // ---------------------------------------------------------------------
    // Bottom-left: a mask for every attempt left, and the version
    // ---------------------------------------------------------------------
    Column {
        id: corner
        x: surface.width * (surface.portrait ? 0.08 : 0.17) - 10 * surface.ui
        y: surface.height * (surface.portrait ? 0.84 : 0.77)
        spacing: 10 * surface.ui
        opacity: menu.opacity

        Row {
            id: masksRow
            spacing: 6 * surface.ui
            transform: Translate { id: masksNudge }

            Repeater {
                model: surface.lock ? surface.lock.maxHearts : 3

                Item {
                    id: maskSlot
                    readonly property bool whole: surface.lock !== null && index < surface.lock.heartsShown
                    width: 28 * surface.ui
                    height: 37 * surface.ui

                    Image {
                        anchors.fill: parent
                        visible: full.status === Image.Ready
                        source: Theme.art + "hud/mask-empty.png"
                        fillMode: Image.PreserveAspectFit
                        mipmap: true
                    }

                    // A lost mask bursts outward; a mended one settles back in
                    Image {
                        id: full
                        anchors.fill: parent
                        source: Theme.art + "hud/mask.png"
                        fillMode: Image.PreserveAspectFit
                        mipmap: true
                        opacity: maskSlot.whole ? 1 : 0
                        scale: maskSlot.whole ? 1 : 1.6
                        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutQuad } }
                        Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutQuad } }
                    }

                    // Without the game's art, the drawn mask
                    HeartContainer {
                        anchors.fill: parent
                        visible: full.status !== Image.Ready
                        animated: surface.lock ? surface.lock.tallyLoaded : false
                        healDelay: index * 180
                        fill: maskSlot.whole ? 1 : 0
                    }
                }
            }
        }

        Text {
            text: osRelease.text().trim()
                + (surface.hasBattery ? "   ·   " + Math.round(surface.battery.percentage * 100) + "%" + (surface.charging ? " ⚡" : "") : "")
            font.family: Theme.fontBook
            font.pixelSize: 17 * surface.ui
            color: "#9db6cf"
        }
    }

    // Bottom-right: the Knight, where the studio's mark sits
    Column {
        x: surface.width * (surface.portrait ? 0.88 : 0.83) - width / 2
        y: surface.height * (surface.portrait ? 0.83 : 0.755)
        spacing: 6 * surface.ui
        opacity: menu.opacity

        Image {
            id: knight
            anchors.horizontalCenter: parent.horizontalCenter
            width: 76 * surface.ui
            height: width
            source: Theme.art + "hud/knight.png"
            mipmap: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: surface.lock ? surface.lock.user : ""
            font.family: Theme.fontBook
            font.pixelSize: 21 * surface.ui
            font.weight: Font.DemiBold
            color: "#e6eef7"
        }
    }

    // ---------------------------------------------------------------------
    // Taking damage: a pale soul-blue flash, the edges darken and everything jolts
    // ---------------------------------------------------------------------
    Rectangle {
        id: hitFlash
        anchors.fill: parent
        color: "#bfe0ff"
        opacity: 0
    }

    Shape {
        id: hurtShade
        anchors.fill: parent
        opacity: 0

        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: surface.width / 2
                centerY: surface.height / 2
                centerRadius: Math.max(surface.width, surface.height) * 0.7
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.4; color: "#00000000" }
                GradientStop { position: 1.0; color: "#f0000000" }
            }
            startX: 0; startY: 0
            PathLine { x: surface.width; y: 0 }
            PathLine { x: surface.width; y: surface.height }
            PathLine { x: 0; y: surface.height }
            PathLine { x: 0; y: 0 }
        }
    }

    ParallelAnimation {
        id: hurt
        SequentialAnimation {
            NumberAnimation { target: hitFlash; property: "opacity"; to: 0.28; duration: 50 }
            NumberAnimation { target: hitFlash; property: "opacity"; to: 0; duration: 380; easing.type: Easing.OutQuad }
        }
        SequentialAnimation {
            NumberAnimation { target: hurtShade; property: "opacity"; to: 1; duration: 70 }
            NumberAnimation { target: hurtShade; property: "opacity"; to: 0; duration: 900; easing.type: Easing.InQuad }
        }
        SequentialAnimation {
            NumberAnimation { target: shakeNudge; property: "x"; to: -14 * surface.ui; duration: 40 }
            NumberAnimation { target: shakeNudge; property: "x"; to: 12 * surface.ui; duration: 60 }
            NumberAnimation { target: shakeNudge; property: "x"; to: -7 * surface.ui; duration: 55 }
            NumberAnimation { target: shakeNudge; property: "x"; to: 3 * surface.ui; duration: 45 }
            NumberAnimation { target: shakeNudge; property: "x"; to: 0; duration: 40 }
        }
        SequentialAnimation {
            NumberAnimation { target: masksNudge; property: "x"; to: -7 * surface.ui; duration: 40 }
            NumberAnimation { target: masksNudge; property: "x"; to: 6 * surface.ui; duration: 60 }
            NumberAnimation { target: masksNudge; property: "x"; to: -3 * surface.ui; duration: 55 }
            NumberAnimation { target: masksNudge; property: "x"; to: 0; duration: 45 }
        }
    }

    Connections {
        target: surface.lock
        function onDamaged() {
            hurt.restart();
        }
    }

    // Unlocking fades to black, as Start Game does
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: surface.lock && surface.lock.unlocking ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 460; easing.type: Easing.InQuad } }
    }

    // The title fades in, then the menu
    SequentialAnimation {
        id: intro
        running: true
        PauseAnimation { duration: 120 }
        ParallelAnimation {
            NumberAnimation { target: logo; property: "opacity"; to: 1; duration: 1700; easing.type: Easing.OutCubic }
            NumberAnimation { target: logo; property: "scale"; to: 1; duration: 2400; easing.type: Easing.OutCubic }
            SequentialAnimation {
                PauseAnimation { duration: 650 }
                NumberAnimation { target: menu; property: "opacity"; to: 1; duration: 900; easing.type: Easing.OutCubic }
            }
            SequentialAnimation {
                PauseAnimation { duration: 800 }
                ScriptAction { script: pointerUnfurl.restart() }
            }
        }
    }

    // ---------------------------------------------------------------------
    // Keyboard: type the password anywhere; arrows move through the menu
    // ---------------------------------------------------------------------
    TextInput {
        id: input
        width: 1
        height: 1
        opacity: 0
        focus: true
        echoMode: TextInput.Password
        readOnly: surface.lock ? (surface.lock.authenticating || surface.lock.unlocking) : false

        onTextEdited: {
            if (surface.lock) surface.lock.buffer = text;
            surface.select(0);
        }
        Keys.onReturnPressed: surface.activate(surface.selected)
        Keys.onEnterPressed: surface.activate(surface.selected)
        Keys.onEscapePressed: {
            if (surface.armed >= 0) surface.armed = -1;
            else if (surface.lock) surface.lock.buffer = "";
        }
        Keys.onUpPressed: surface.select(surface.selected - 1)
        Keys.onDownPressed: surface.select(surface.selected + 1)
        Keys.onTabPressed: surface.select(surface.selected + 1)
        Keys.onBacktabPressed: surface.select(surface.selected - 1)

        Connections {
            target: surface.lock
            function onBufferChanged() {
                if (input.text !== surface.lock.buffer) input.text = surface.lock.buffer;
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: input.forceActiveFocus()
    }

    Component.onCompleted: input.forceActiveFocus()
}
