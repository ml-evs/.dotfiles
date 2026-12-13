#!/usr/bin/env bash
# Tell herdr which repo this Claude session is working in, for the agent sidebar.
#
# Agents start from a top directory (e.g. ~/repos) and pick a repo themselves, so the herdr
# workspace says nothing. This follows the session instead: the repo holding the file a tool
# just touched (Read/Edit/Write/Grep/Glob paths), else the repo holding the session's cwd
# (which tracks `cd` in Bash). Reported as pane metadata tokens $repo and $branch; rows in
# .config/herdr/config.toml display them. Runs beside herdr's own herdr-agent-state.sh.
#
# Hooked on SessionStart and PostToolUse in claude/settings.json. Silent no-op outside herdr.
set -u

[[ ${HERDR_ENV:-} == 1 && -n ${HERDR_PANE_ID:-} ]] || exit 0
command -v herdr >/dev/null && command -v jq >/dev/null || exit 0

input=$(cat)
IFS=$'\x1f' read -r event cwd path < <(jq -r '[
    .hook_event_name // "",
    .cwd // "",
    (.tool_input // {} | .file_path // .notebook_path // .path // "")
] | join("\u001f")' <<<"$input")
[[ -n $cwd ]] || exit 0

# Prefer the touched path (a file or directory; walk up to something that exists)
dir=
if [[ -n $path ]]; then
    [[ $path == /* ]] || path=$cwd/$path
    dir=$path
    while [[ -n $dir && ! -d $dir ]]; do dir=${dir%/*}; done
fi
top=
[[ -n $dir ]] && top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
[[ -z $top ]] && top=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)

if [[ -n $top ]]; then
    repo=${top##*/}
    branch=$(git -C "$top" branch --show-current 2>/dev/null)
elif [[ $event == SessionStart ]]; then
    # not in a repo yet: show where the session started, until it picks one
    repo=${cwd/#$HOME/\~} branch=
else
    exit 0 # a tool outside any repo: keep showing the last repo
fi

# Only talk to herdr when the value changes
state=${XDG_RUNTIME_DIR:-/tmp}/herdr-repo-token.$HERDR_PANE_ID
new="$repo"$'\t'"$branch"
[[ -f $state && "$(<"$state")" == "$new" ]] && exit 0
printf '%s' "$new" >"$state"

args=(--source dotfiles:repo --seq "$(date +%s%N)" --token "repo=$repo")
if [[ -n $branch ]]; then args+=(--token "branch=$branch"); else args+=(--clear-token branch); fi
herdr pane report-metadata "${args[@]}" "$HERDR_PANE_ID" >/dev/null 2>&1 || rm -f "$state"
exit 0
