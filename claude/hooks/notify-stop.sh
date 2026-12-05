#!/usr/bin/env bash
# Claude Code Stop hook: desktop notification as "Claude Code".
# dunst's [claude] rule (.config/dunst/dunstrc) matches the appname and
# runs sound.sh, which plays the STALKER PDA chime (.config/dunst/pda.mp3).
# Never fails or blocks.
input=$(cat)
dir=$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null)
notify-send -a "Claude Code" "Claude finished" "${dir:+${dir/#$HOME/\~}}" >/dev/null 2>&1 &
exit 0
