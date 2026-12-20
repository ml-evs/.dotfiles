#!/usr/bin/env bash
# Claude Code Stop hook: desktop notification as "Claude Code".
# dunst's [claude] rule (.config/dunst/dunstrc) matches the appname and
# runs sound.sh, which plays the STALKER PDA chime (.config/dunst/pda.mp3).
# Never fails or blocks.
# herdr sends its own notification, to whichever machine it is being viewed from
[[ ${HERDR_ENV:-} == 1 ]] && exit 0
input=$(cat)
dir=$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null)
notify-send -a "Claude Code" "Claude finished" "${dir:+${dir/#$HOME/\~}}" >/dev/null 2>&1 &
exit 0
