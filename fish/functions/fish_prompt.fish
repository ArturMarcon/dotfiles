function fish_prompt --description 'Write out the prompt'
        set -l last_status $status

        # Hyrule's forest colours, or Hallownest's (desktop_theme, see conf.d/hyrule.fish);
        # in Hallownest the heart is a soul orb
        set -l palette 669b62 7cc8b4 8a3a52 9aca68 c8df7c e0404f e6ad5c
        set -l heart '♥'
        if test "$desktop_theme" = hallownest
                set palette 70798d 84a7c0 5f6a80 808fb2 c8d3ea eef1f8 c7b07b
                set heart '◉'
        end
        set -l dim $palette[1]
        set -l teal $palette[2]
        set -l lost $palette[3]
        set -l leaf $palette[4]
        set -l lime $palette[5]
        set -l heartc $palette[6]
        set -l amber $palette[7]

        # Once a command runs (fish_transient_prompt), its prompt collapses to the heart line
        set -l final (contains -- --final-rendering $argv; and echo 1)

        if test -z "$final"
                set_color $teal
                echo -n '◆ '
                set_color --bold $lime
                echo -n $USER
                set_color --reset
                set_color $dim
                echo -n '@'
                set_color $leaf
                echo -n (prompt_hostname)

                set_color $dim
                echo -n ':'

                # Stamina spent: how long the last command took, when it was a while
                if test "$CMD_DURATION" -ge 3000
                        set_color $amber
                        echo -n ' ◔ '(__hyrule_duration $CMD_DURATION)
                end
                echo
        end

        # A full heart while things go well; a failed command costs it
        if test $last_status -eq 0
                set_color $heartc
                echo -n "$heart "
        else
                set_color $lost
                echo -n "♡ $last_status "
        end

        # Past prompts fade back so the live one stands out
        if test -n "$final"
                set_color $dim
        else
                set_color $lime
        end
        echo -n '➤ '
        set_color --reset
end
