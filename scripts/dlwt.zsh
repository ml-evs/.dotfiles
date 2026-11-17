# Shell wrapper for dlwt: `dlwt new ...` cds into the new worktree.
# A script can't change its parent shell's directory, so source this from
# .zshrc (works in bash too):  source ~/.dotfiles/scripts/dlwt.zsh
dlwt() {
    if [[ $1 == new ]]; then
        local dir
        dir=$(command dlwt "$@") || return
        [[ -d $dir ]] && cd "$dir"
    else
        command dlwt "$@"
    fi
}
