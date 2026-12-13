# Wraps tuicr (source from .zshrc or .bashrc). If the review was exported while tuicr ran
# (answering yes to `:wq`, or `y`), it is saved in this checkout (see scripts/tuicr-to-claude):
# run `/wtr` in the Claude session that owns the checkout to work through it.
# Set TUICR_NEW_CLAUDE=1 to start a new Claude in this pane on the review instead.
tuicr() {
    local dir marker review
    dir="${XDG_STATE_HOME:-$HOME/.local/state}/tuicr-reviews"
    mkdir -p "$dir"
    marker=$(mktemp)
    command tuicr "$@"
    review=$(find "$dir" -name '*.md' -newer "$marker" | sort | tail -n 1)
    rm -f "$marker"
    [ -n "$review" ] || return 0
    if [ "${TUICR_NEW_CLAUDE:-}" = 1 ]; then
        claude "Work through the code review in $review: address each comment in this checkout, then summarise what you changed. Ask me first if a comment is unclear."
    else
        echo "tuicr: review saved; run /wtr in this checkout's Claude session ($review)"
    fi
}
