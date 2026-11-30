pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Two looks: Hyrule (Breath of the Wild) and Hallownest (Hollow Knight). The
// current one is a word in ~/.local/state/desktop-theme, written by
// scripts/theme-switch.sh; every colour below follows it live.
QtObject {
    id: theme

    property string current: "hyrule"
    readonly property bool hk: current === "hallownest"

    property FileView stateFile: FileView {
        path: Quickshell.env("HOME") + "/.local/state/desktop-theme"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            var word = text().trim();
            theme.current = word === "hallownest" ? "hallownest" : "hyrule";
        }
        onLoadFailed: theme.current = "hyrule"
    }

    // Hallownest's game art (sprites from the game, kept out of this repo): set up
    // by scripts/hallownest-assets.py from the UI sprite pack
    readonly property string art: "file://" + Quickshell.env("HOME") + "/.local/share/hallownest/"

    // Each colour is "Hallownest : Hyrule". Hallownest is sampled from the Bench
    // Sanctuary loop: void black, cathedral blues, pale soul-white and lumafly
    // light, with infection orange for alerts.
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

    // Bar: the game's HUD floats over the scene, so only a soft shade from the top edge
    // (Hallownest: the black of the inventory screen, fading out)
    readonly property color hudShade: hk ? "#f0000000" : "#a6050e0c"
    readonly property color hudShadow: hk ? "#f0000000" : "#e6020807"
    readonly property color hudText: hk ? "#eef1f8" : "#f6f2e4"
    readonly property color hudTextDim: hk ? "#a3adc2" : "#c5c8b2"

    // Inventory slots: dark glass with a thin cream frame
    readonly property color slotFill: hk ? "#9905070d" : "#99050e0c"
    readonly property color slotFillHover: hk ? "#cc111b2c" : "#cc12261f"
    readonly property color slotBorder: hk ? "#66dfe5f2" : "#66eef3d6"
    readonly property color slotBorderHover: hk ? "#d9dfe5f2" : "#d9eef3d6"
    readonly property color gaugeTrack: hk ? "#33dfe5f2" : "#33eef3d6"

    // Sheikah tech: blue when awake or selected (matches the cursor's clickable state)
    readonly property color sheikah: hk ? "#a9cbff" : "#4fd2ff"
    readonly property color sheikahFill: hk ? "#d90b1630" : "#d90a2733"
    readonly property color ember: hk ? "#f0803c" : "#ff9a3d"          // Fire rod / Goron forge glow
    readonly property color sound: hk ? "#b6a8ff" : "#b38cff"          // The game's sound meter

    // Pause-menu popups
    readonly property color menuFill: hk ? "#f204060b" : "#eb050e0c"
    readonly property color menuBorder: hk ? "#4ddfe5f2" : "#4deef3d6"
    readonly property color menuInner: hk ? "#1fdfe5f2" : "#1feef3d6"

    // Panels (chamfered HUD plates)
    readonly property color panelFill: hk ? "#8c0e1a2e" : "#8c0e372e"
    readonly property color panelHover: hk ? "#cc1c3150" : "#cc1e4a38"
    readonly property color panelActive: hk ? "#e62a4466" : "#e629543d"
    readonly property color panelStroke: hk ? "#802a4466" : "#8035694c"
    readonly property color popupFill: hk ? "#f7070c18" : "#f70a2420"
    readonly property color popupStroke: hk ? "#a6a3b9dc" : "#a69aca68"

    // Inventory (file manager), after the game's inventory screen: cream strips,
    // dark glass slots, the gold frame on the selected item
    readonly property color invCream: hk ? "#e6eaf3" : "#f3efe0"
    readonly property color invCreamShade: hk ? "#c3cad9" : "#d9d2b8"
    readonly property color invInk: hk ? "#0a0d15" : "#1d1c18"
    readonly property color invInkSoft: hk ? "#3a4152" : "#4a473c"
    readonly property color invTabFaded: hk ? "#aeb6c6" : "#c9c2a8"
    readonly property color invBackdrop: hk ? "#e6000000" : "#8c060b09"
    readonly property color invPanel: hk ? "#b30a0e18" : "#a6141713"
    readonly property color invSlot: hk ? "#e605070c" : "#d90c0d0b"
    readonly property color invSlotEmpty: hk ? "#80090d16" : "#73121411"
    readonly property color invSlotBorder: hk ? "#40e6eaf3" : "#33f3efe0"
    readonly property color invSlotBorderEmpty: hk ? "#1ce6eaf3" : "#1cf3efe0"
    readonly property color invGold: hk ? "#f4f6fc" : "#f6d36b"
    readonly property color invRupee: hk ? "#b9c3d3" : "#3cc46e"

    // Desktop widgets: the menus' glass, quiet over the wallpaper, full strength on hover
    readonly property color widgetFill: hk ? "#d904060b" : "#cc050e0c"
    readonly property real widgetRestOpacity: 0.55

    // Text
    readonly property color textPrimary: hk ? "#e6ebf5" : "#eef3d6"
    readonly property color textSecondary: hk ? "#9fb2cf" : "#a9c08a"
    readonly property color textMuted: hk ? "#55658a" : "#5f7d55"

    // Heart Containers & Stamina Wheel
    readonly property color heartRed: hk ? "#f2f4fa" : "#e0404f"
    readonly property color heartLight: hk ? "#ffffff" : "#ff8a86"
    readonly property color heartRim: hk ? "#0b0e16" : "#f5e6c8"
    readonly property color heartEmpty: hk ? "#99040609" : "#99050e0c"
    readonly property color heartEmptyRim: hk ? "#8cdfe5f2" : "#b3eef3d6"
    readonly property color stamina: hk ? "#f2f4fa" : "#b4dc5a"
    readonly property color staminaTrack: hk ? "#33f2f4fa" : "#33b4dc5a"

    // Typography & Sizing
    readonly property string fontDisplay: hk ? "Cinzel" : "Noto Serif"
    // Running text: Hallownest sets it in a book face, like the game's descriptions
    readonly property string fontBook: hk ? "EB Garamond" : "Noto Serif"
    readonly property string fontUi: hk ? "EB Garamond" : "Noto Sans"
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeMedium: 13
    readonly property int fontSizeLarge: 15

    readonly property int barHeight: 36
    // Hyprland's outer gap (general.gaps_out in hypr/style-layout.lua): windows start
    // this far below the bar, so the HUD centres itself in the bar plus this strip
    readonly property int windowGap: 5
    readonly property int pillHeight: 26
    readonly property int slotSize: 24
    readonly property int wheelSize: 26
    readonly property int cut: 5
    readonly property int iconSize: 15

    // Animation Durations
    readonly property int animDurationFast: 150
    readonly property int animDurationNormal: 250
    readonly property int animDurationSlow: 450
}
