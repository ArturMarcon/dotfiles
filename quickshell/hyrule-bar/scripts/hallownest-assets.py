#!/usr/bin/env -S uv run --quiet --script
# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Set up the Hallownest theme's game art from a Hollow Knight UI sprite pack.

    hallownest-assets.py ~/Downloads/"Inventory & UI-....zip"

The sprites are the game's own artwork, so they stay out of this (public)
dotfiles repo: they are copied, trimmed, into ~/.local/share/hallownest/ under
the short names the bar, lock screen and Inventory look for.
"""

import io
import pathlib
import sys
import zipfile

from PIL import Image, ImageFilter

OUT = pathlib.Path.home() / ".local/share/hallownest"

# short name -> file in the pack (under "Inventory & UI/"), or (file, box) to cut
# one sprite out of an atlas
PICKS = {
    # HUD
    "hud/mask.png": "select_game_HUD_0001_health.png",
    "hud/mask-steel.png": "select_game_HUD_0001_health_steel.png",
    "hud/mask-empty.png": ("HUD main - atlas0.png", (786, 570, 840, 645)),
    "hud/vessel.png": "select_game_HUD_0002_health_frame.png",
    "hud/soul-orb.png": "soul_orb_full_v020000.png",
    "hud/knight.png": "Inv_0029_spell_core.png",
    "hud/geo.png": "select_game_HUD_coin_v020004.png",
    # Menu ornaments
    "ui/pointer.png": "Pointers/main_menu_pointer_anim0010.png",
    "ui/corner.png": "Fleurs/overscan_corner_fleur009.png",
    "ui/divider.png": "Fleurs/Warning_Fleur0007.png",
    "ui/swirl.png": "Fleurs/bottom_fleur0004.png",
    "ui/crest-wings.png": "Fleurs/gg_board_UI_top_0004.png",
    "ui/crest-lotus.png": "Fleurs/GG_board_top_fleur0007.png",
    "ui/crest-low.png": "Fleurs/gg_board_UI_bottom_0004.png",
    "ui/rule.png": "Pointers/Map_marker_backboard.png",
    "ui/side.png": "Fleurs/achievement_fleur0005.png",
    "ui/emblem.png": "Loading icons/save_icon.png",
    "ui/cursor.png": "Pointers/Inv_0014_selection_cursor.png",
    "ui/crest-pause.png": "Fleurs/pause_top_fleur0008.png",
    "ui/header.png": ("Fleurs/atlas0 #011014.png", (98, 31, 580, 102)),
    "ui/header-scroll.png": ("Fleurs/atlas0 #011014.png", (6, 144, 680, 314)),
    "ui/mask-line.png": ("SpriteAtlasTexture-UI (Group 0)-2048x2048-fmt12.png", (1106, 1454, 1472, 1525)),
    "ui/knight-silhouette.png": "Loading icons/loading_icon_new0000.png",
    # Menu entries (the rest reuse an item or the emblem)
    "menu/nail.png": "nail, old - Inv_0033_inv_nail_01.png",
    "menu/compass.png": "Charms/Wayward Compass - charm_sprite_03.png",
    "menu/dream.png": "dream_gate_inv_icon.png",
    "menu/kingsoul.png": "Charms/Kingsoul - charm_white_full.png",
    "menu/void-heart.png": "Charms/Void Heart - charm_black.png",
    # Inventory items, one per kind of file
    "items/dir.png": "inv_item__0006_area_map.png",
    "items/doc.png": "inv_item__0013_wanderers-journal.png",
    "items/code.png": "inv_item__0004_quill.png",
    "items/pdf.png": "inv_item__0012_hallownest-seal.png",
    "items/image.png": "Lumafly_Lantern0000.png",
    "items/video.png": "dream_nail_0000_4.png",
    "items/audio.png": "Charms/Carefree Melody - charm_grimmkin_05.png",
    "items/archive.png": "inv_item__0011_arcane-egg.png",
    "items/app.png": "items__0000_crystal-heart.png",
    "items/book.png": "inv_item_map_quill_combined.png",
    "items/other.png": "inv_rancid_egg.png",
    "items/geo.png": "Geo - HUD_coin_v020004.png",
}

# The main menu pointer unfurling, kept on its full canvas so the frames line up
for i in range(11):
    PICKS[f"ui/pointer-anim/{i:02d}.png"] = f"Pointers/main_menu_pointer_anim{i:04d}.png"
# The loading screen's Knight walking in place, also on its full canvas
for i in range(8):
    PICKS[f"ui/loading/{i:02d}.png"] = f"Loading icons/loading_icon_new{i:04d}.png"

# Sprites cut with a scrap of a neighbour in the corner: keep the main shape only
LARGEST_ONLY = {"ui/cursor.png", "hud/mask-empty.png", "items/code.png"}

# Glowing sprites wanted as a crisp shape at icon size: drop the glow, keep the core
CORE_ONLY = {"ui/knight-silhouette.png"}


def largest_only(im: Image.Image) -> Image.Image:
    """Clear every opaque island but the biggest one."""
    alpha = im.getchannel("A")
    w, h = im.size
    px = alpha.load()
    label = [0] * (w * h)
    sizes = {}
    for start in range(w * h):
        if label[start] or px[start % w, start // w] <= 24:
            continue
        lab = len(sizes) + 1
        stack, n = [start], 0
        label[start] = lab
        while stack:
            i = stack.pop()
            n += 1
            x, y = i % w, i // w
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                j = ny * w + nx
                if 0 <= nx < w and 0 <= ny < h and not label[j] and px[nx, ny] > 24:
                    label[j] = lab
                    stack.append(j)
        sizes[lab] = n
    if len(sizes) < 2:
        return im
    keep = max(sizes, key=sizes.get)
    # faint edge pixels belong to whichever island they touch: keep only those near the main one
    mask = Image.new("L", im.size, 0)
    mask.putdata([255 if l == keep else 0 for l in label])
    mask = mask.filter(ImageFilter.MaxFilter(3))
    out = im.copy()
    out.putalpha(Image.composite(alpha, Image.new("L", im.size, 0), mask))
    return out


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    with zipfile.ZipFile(sys.argv[1]) as pack:
        names = {n.split("/", 1)[1]: n for n in pack.namelist() if "/" in n}
        for short, pick in PICKS.items():
            src, cut = pick if isinstance(pick, tuple) else (pick, None)
            if src not in names:
                print(f"missing in the pack: {src}")
                continue
            im = Image.open(io.BytesIO(pack.read(names[src]))).convert("RGBA")
            if cut:
                im = im.crop(cut)
            if short in LARGEST_ONLY:
                im = largest_only(im)
            if short in CORE_ONLY:
                im.putalpha(im.getchannel("A").point(lambda a: max(0, min(255, (a - 190) * 4))))
            box = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
            if box and "/pointer-anim/" not in short and "/loading/" not in short:
                im = im.crop(box)
            dst = OUT / short
            dst.parent.mkdir(parents=True, exist_ok=True)
            im.save(dst)
            print(f"{short:24} {im.size[0]}x{im.size[1]}")


if __name__ == "__main__":
    main()
