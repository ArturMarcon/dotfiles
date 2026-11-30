pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Runs a theme change: the veil (ThemeVeil, one per screen) covers every
// screen, scripts/theme-apply.sh switches everything underneath while it's
// hidden, then the veil lifts on the new theme. Into Hallownest the void
// swallows the screens; back to Hyrule a Sheikah scanline carries you there.
Singleton {
    id: sw

    property string target: ""
    property bool running: false
    property real progress: 0      // how much of the screens the veil covers
    property real emblem: 0        // the mask / Sheikah eye shown while covered
    property real time: 0          // seconds, drives the shaders' motion
    readonly property bool toVoid: target === "hallownest"

    function switchTo(name) {
        if (running || (name !== "hyrule" && name !== "hallownest") || name === Theme.current) return;
        target = name;
        progress = 0;
        emblem = 0;
        time = 0;
        running = true;
        cover.restart();
    }

    function toggle() {
        switchTo(Theme.hk ? "hyrule" : "hallownest");
    }

    FrameAnimation {
        running: sw.running
        onTriggered: sw.time += frameTime
    }

    NumberAnimation {
        id: cover
        target: sw
        property: "progress"
        from: 0
        to: 1
        duration: sw.toVoid ? 2300 : 1700
        easing.type: sw.toVoid ? Easing.InCubic : Easing.InOutSine
        onFinished: {
            emblemIn.restart();
            applyProc.exec([String(Qt.resolvedUrl("scripts/theme-apply.sh")).replace("file://", ""), sw.target]);
            settle.waited = 0;
            settle.restart();
        }
    }

    NumberAnimation {
        id: emblemIn
        target: sw
        property: "emblem"
        from: 0
        to: 1
        duration: 450
        easing.type: Easing.OutCubic
    }

    Process {
        id: applyProc
    }

    // Lift the veil once the new theme has landed (or give up waiting after 4 s),
    // leaving the emblem on screen for a moment either way
    Timer {
        id: settle
        property int waited: 0
        interval: 100
        repeat: true
        onTriggered: {
            waited += interval;
            if ((Theme.current === sw.target && waited >= 900) || waited >= 4000) {
                stop();
                reveal.restart();
            }
        }
    }

    ParallelAnimation {
        id: reveal
        NumberAnimation { target: sw; property: "emblem"; to: 0; duration: 350; easing.type: Easing.InCubic }
        SequentialAnimation {
            PauseAnimation { duration: 200 }
            NumberAnimation {
                target: sw
                property: "progress"
                to: 0
                duration: sw.toVoid ? 1500 : 1400
                easing.type: sw.toVoid ? Easing.OutCubic : Easing.InOutSine
            }
        }
        onFinished: sw.running = false
    }
}
