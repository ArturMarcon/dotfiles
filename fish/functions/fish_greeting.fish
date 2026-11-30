function fish_greeting --description 'Animated greeting for the desktop theme, once per login'
        # The marker lives in the runtime dir, which is cleared on logout/reboot
        set -l marker $XDG_RUNTIME_DIR/hyrule-greeted
        test -e $marker; and return
        touch $marker

        # Hallownest (Hollow Knight) or Hyrule, see conf.d/hyrule.fish
        if test "$desktop_theme" = hallownest
                set -l lines \
                        "The lumaflies drift quietly above the bench." \
                        "The city's rain falls without end." \
                        "Your shell is whole, your soul vessel full." \
                        "Somewhere below, the void stirs." \
                        "Cornifer is humming nearby. A new map, perhaps." \
                        "No cost too great."
                set -l text (printf '◆ Hallownest awaits, Artur.\n  %s' (random choice $lines) | string collect)

                if type -q tte
                        # The words are drawn into the void, then burst out pale as soul
                        printf '%s' $text | tte --canvas-width 0 --canvas-height 0 --anchor-canvas nw --frame-rate 60 \
                                blackhole --blackhole-color 2a3346 --star-colors f6f8fd dae0ef a9c6da 6f8fc0 \
                                --final-gradient-stops f6f8fd c8d3ea 6f8fc0 --final-gradient-direction horizontal \
                                --final-gradient-steps 6
                else
                        set_color e6eaf4
                        printf '%s\n' $text
                        set_color --reset
                end
                echo
                return
        end

        set -l lines \
                "The wilds are calm today." \
                "A fair wind blows across the plateau." \
                "Your stamina is full." \
                "The shrines hum softly in the distance." \
                "Somewhere nearby, a Korok is hiding." \
                "The campfire is still warm."
        set -l text (printf '◆ Hyrule awaits, Artur.\n  %s' (random choice $lines) | string collect)

        if type -q tte
                # Light beams sweep in like sun through the canopy, then settle lime to teal
                printf '%s' $text | tte --canvas-width 0 --canvas-height 0 --anchor-canvas nw --frame-rate 60 \
                        beams --beam-delay 1 --beam-row-speed-range 60-120 --beam-column-speed-range 20-30 \
                        --beam-gradient-stops eef3c4 c8df7c 7cc8b4 --beam-gradient-frames 2 \
                        --final-gradient-stops c8df7c 9aca68 7cc8b4 --final-gradient-direction horizontal \
                        --final-gradient-frames 1 --final-gradient-steps 6 --final-wipe-speed 6
        else
                set_color c8df7c
                printf '%s\n' $text
                set_color --reset
        end
        echo
end
