import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

// Wallpapers: a video loop on landscape screens, a still on portrait ones (the
// vertical monitor), for whichever desktop theme is on. The video is decoded on the Intel iGPU (VAAPI)
// and drawn straight from GPU memory, so it costs the CPU very little;
// hypr/autostart.lua starts this with the environment that keeps the NVIDIA
// GPU out of it.
ShellRoot {
    id: root
    readonly property string dir: Quickshell.env("HOME") + "/wallpapers/"
    // The desktop theme (~/.local/state/desktop-theme, see
    // hyrule-bar/scripts/theme-apply.sh): Hyrule or Hallownest
    property bool hallownest: false
    FileView {
        path: Quickshell.env("HOME") + "/.local/state/desktop-theme"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.hallownest = text().trim() === "hallownest"
        onLoadFailed: root.hallownest = false
    }

    // Hyrule: a 30 fps copy of link-and-the-forest-temple-botw-moewalls-com.mp4
    // (60 fps): half the decoding, and half the frames Hyprland recomposites and
    // re-blurs behind see-through windows. Hallownest: the Bench Sanctuary loop
    // (already 30 fps) and the night bench on the vertical screen.
    readonly property string animation: dir + (hallownest ? "hallownest-bench-sanctuary.mp4" : "link-and-the-forest-temple-30fps.mp4")
    readonly property string still: dir + (hallownest ? "hallownest-vertical.jpg" : "botw-vertical.jpg")

    // Monitors showing a true fullscreen window (not maximized: that still shows
    // the wallpaper in the gaps and through see-through windows). Their video
    // pauses, since every frame would otherwise still be decoded and composited.
    property var fullscreenOn: ({})

    Process {
        id: fullscreenQuery
        command: ["sh", "-c", "hyprctl -j monitors; echo '<split>'; hyprctl -j clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parts = text.split("<split>");
                    var monitors = JSON.parse(parts[0]);
                    var clients = JSON.parse(parts[1]);
                    var on = {};
                    monitors.forEach(m => {
                        on[m.name] = clients.some(c => c.fullscreen === 2 && c.workspace.id === m.activeWorkspace.id);
                    });
                    root.fullscreenOn = on;
                } catch (e) {
                    root.fullscreenOn = ({});
                }
            }
        }
    }

    Timer {
        id: fullscreenCheck
        interval: 120
        onTriggered: fullscreenQuery.running = true
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["fullscreen", "workspace", "workspacev2", "focusedmon", "focusedmonv2", "closewindow", "movewindow", "movewindowv2"].indexOf(event.name) >= 0)
                fullscreenCheck.restart();
        }
    }

    Component.onCompleted: fullscreenQuery.running = true

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: wall
            required property var modelData
            readonly property bool portrait: modelData.height > modelData.width
            readonly property bool hidden: root.fullscreenOn[modelData.name] === true

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "hyrule-wallpaper"
            color: "black"

            Image {
                visible: wall.portrait
                anchors.fill: parent
                source: wall.portrait ? "file://" + root.still : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            // Each landscape screen plays its own copy: frames can't be shared
            // between windows. No audioOutput, so the sound is never decoded.
            Loader {
                anchors.fill: parent
                active: !wall.portrait

                sourceComponent: Item {
                    MediaPlayer {
                        id: player
                        source: "file://" + root.animation
                        loops: MediaPlayer.Infinite
                        videoOutput: output
                        Component.onCompleted: if (!wall.hidden) play()
                        // A theme change swaps the video, which stops the player
                        onSourceChanged: if (!wall.hidden) play()
                    }

                    Connections {
                        target: wall
                        function onHiddenChanged() {
                            if (wall.hidden) player.pause();
                            else player.play();
                        }
                    }

                    VideoOutput {
                        id: output
                        anchors.fill: parent
                        fillMode: VideoOutput.PreserveAspectCrop
                    }
                }
            }
        }
    }
}
