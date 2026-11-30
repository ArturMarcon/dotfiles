import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    Variants {
        model: Quickshell.screens

        HyruleBar {
        }
    }

    // The desktop widgets get one screen: the laptop, or DP-2 with the lid closed.
    // A new window is made when that changes, since moving a live one between
    // screens crashes Quickshell.
    Variants {
        model: {
            var preferred = ["eDP-1", "DP-2"];
            var screens = Quickshell.screens;
            for (var p = 0; p < preferred.length; p++) {
                for (var i = 0; i < screens.length; i++) {
                    if (screens[i].name === preferred[p]) return [screens[i]];
                }
            }
            return screens.length > 0 ? [screens[0]] : [];
        }

        DesktopWidgets {
        }
    }

    // Theme changes: a veil over every screen while it happens
    Variants {
        model: Quickshell.screens

        ThemeVeil {
        }
    }

    // `qs ipc -p <this file> call theme set hallownest` (or `toggle`)
    IpcHandler {
        target: "theme"
        function set(name: string): void { ThemeSwitcher.switchTo(name); }
        function toggle(): void { ThemeSwitcher.toggle(); }
    }
}
