pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Hyrule (Breath of the Wild) or Hallownest (Hollow Knight), from
// ~/.local/state/desktop-theme; see hyrule-bar/scripts/theme-apply.sh.
// Each colour is "Hallownest : Hyrule".
QtObject {
    id: theme

    property string current: "hyrule"
    readonly property bool hk: current === "hallownest"

    property FileView stateFile: FileView {
        path: Quickshell.env("HOME") + "/.local/state/desktop-theme"
        blockLoading: true
        printErrors: false
        onLoaded: theme.current = text().trim() === "hallownest" ? "hallownest" : "hyrule"
    }

    // The game's sprites for Hallownest, set up by hyrule-bar/scripts/hallownest-assets.py
    readonly property string art: "file://" + Quickshell.env("HOME") + "/.local/share/hallownest/"

    // =========================================================================
    // Hyrule Forest Palette — sampled from the overgrown-shrine painting:
    // deep teal shade, moss & sunlit lime canopy, amber light, heart-red bloom
    // =========================================================================
    readonly property color abyss: hk ? "#05070c" : "#091d1a"        // Deepest Forest Shadow
    readonly property color deepTeal: hk ? "#0a1120" : "#0c2a27"     // Shaded Undergrowth
    readonly property color canopy: hk ? "#0e1a2e" : "#0e372e"       // Dark Canopy
    readonly property color forest: hk ? "#132339" : "#114632"       // Forest Green
    readonly property color pine: hk ? "#1c3150" : "#29543d"         // Pine Needles
    readonly property color moss: hk ? "#2a4466" : "#35694c"         // Shrine Moss
    readonly property color fern: hk ? "#5a7aa3" : "#669b62"         // Fern
    readonly property color leaf: hk ? "#a3b9dc" : "#9aca68"         // Leaf in Light
    readonly property color sunlit: hk ? "#e4ebf8" : "#c8df7c"       // Sunlit Lime (primary accent)
    readonly property color sunbeam: hk ? "#f6f8fd" : "#eef3c4"      // Light through the Arch
    readonly property color shrineTeal: hk ? "#8ccbe6" : "#7cc8b4"   // Tunic & Stream Glint
    readonly property color amber: hk ? "#d9c08a" : "#e6ad5c"        // Warm Daylight
    readonly property color crimson: hk ? "#f0803c" : "#e0404f"      // Heart Red / Alerts

    // Bar Background (darker at the edges, light filtering in at the center)
    readonly property color barEdge: hk ? "#f005070c" : "#f0091d1a"
    readonly property color barCenter: hk ? "#f0101d33" : "#f0113a30"

    // Panels (chamfered HUD plates)
    readonly property color panelFill: hk ? "#8c0e1a2e" : "#8c0e372e"
    readonly property color panelHover: hk ? "#cc1c3150" : "#cc1e4a38"
    readonly property color panelActive: hk ? "#e62a4466" : "#e629543d"
    readonly property color panelStroke: hk ? "#802a4466" : "#8035694c"
    readonly property color popupFill: hk ? "#f7070c18" : "#f70a2420"
    readonly property color popupStroke: hk ? "#a6a3b9dc" : "#a69aca68"

    // Text
    readonly property color textPrimary: hk ? "#e6ebf5" : "#eef3d6"
    readonly property color textSecondary: hk ? "#9fb2cf" : "#a9c08a"
    readonly property color textMuted: hk ? "#55658a" : "#5f7d55"

    // Heart Containers & Stamina Wheel
    readonly property color heartRed: hk ? "#f2f4fa" : "#e0404f"
    readonly property color heartLight: hk ? "#ffffff" : "#ff8a86"
    readonly property color heartRim: hk ? "#0b0e16" : "#f5e6c8"
    readonly property color heartEmpty: hk ? "#a604060b" : "#a6051411"
    readonly property color heartEmptyRim: hk ? "#80dfe5f2" : "#80c8df7c"
    readonly property color stamina: hk ? "#f2f4fa" : "#b4dc5a"
    readonly property color staminaTrack: hk ? "#33f2f4fa" : "#33b4dc5a"

    // Typography & Sizing
    readonly property string fontDisplay: hk ? "Cinzel" : "Noto Serif"
    readonly property string fontUi: "Noto Sans"
    readonly property string fontBook: hk ? "EB Garamond" : "Noto Serif"
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeMedium: 13
    readonly property int fontSizeLarge: 15

    readonly property int barHeight: 36
    readonly property int pillHeight: 26
    readonly property int cut: 5
    readonly property int iconSize: 15

    // Animation Durations
    readonly property int animDurationFast: 150
    readonly property int animDurationNormal: 250
    readonly property int animDurationSlow: 450
}
