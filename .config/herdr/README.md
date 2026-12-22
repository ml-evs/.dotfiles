# herdr setup

What this config needs beyond herdr itself, and what could be dropped.
Reload the config with `prefix+r` (`prefix` is `ctrl+a`).

## What runs where

|                    | Hosts sessions (laptop, remote)                              | Only views them (desktop)            |
| ------------------ | ------------------------------------------------------------ | ------------------------------------ |
| **Always running** | `herdr-claude-labels` user service                           | nothing                              |
| **Runs briefly**   | Claude hooks: `herdr-agent-state.sh`, `herdr-repo-token.sh`  | dunst's `sound.sh`, once per popup   |
| **Run by hand**    | `scripts/cs`                                                 | nothing                              |
| **Config**         | hooks in `claude/settings.json`                              | this directory, `.config/dunst`      |
| **Needs**          | `python3`, `jq`                                              | dunst, `paplay`                      |

A machine that does both needs both columns. The sidebar is drawn by the machine you are sitting
at, from its own `config.toml`, including when viewing sessions on another machine.

## The pieces

- **`scripts/herdr-claude-labels`** (service) fills in `$topic` (a short label written by Haiku) and
  `$age` (time since the last message), and sorts agents newest first. It covers every running herdr
  session. It polls every 5 seconds, with a few `herdr` calls plus one per Claude pane, and makes
  one Haiku call after each turn (about every two minutes during long ones). If it stops, ages
  expire within three minutes and labels go stale; if it never ran, labels are blank.
  Check it with `scripts/herdr-claude-labels --once`.
- **`claude/hooks/herdr-repo-token.sh`** fills in `$repo` and `$branch`, at session start and after
  each tool call.
- **`claude/hooks/herdr-agent-state.sh`** is herdr's own integration, from
  `herdr integration install claude`. herdr needs it to resume conversations after a server restart.
- **`scripts/cs`** lists every Claude session on the machine it runs on, newest first, and opens the
  one you pick: focusing its herdr pane, attaching, or resuming. `a 7 9-12` archives and
  `cs --archived` lists those. Archiving only hides sessions from `cs`, and is kept per machine in
  `~/.local/state/cs/archived.json`. `cs --gather 3` collects the last 3 days of sessions into one
  workspace of named tabs.
- **Slow shell commands** (over 10 seconds) show up in the agent list through the
  [herdr-ohmyzsh](https://github.com/robbyrussell/herdr-ohmyzsh) plugin. The wrapper in
  `zshrc.global` adds the command, exit code, duration and finish time, and lets them sort with the
  Claude sessions. They are reported as the agent "letta", because herdr removes unknown agents as
  soon as the prompt returns. Entries clear at the next command in that pane. Programs in `HERDR_OMZ_IGNORE` are skipped, `python` among them.
- **`hpin [name]`** keeps the current terminal in the agent list and shows its last command, however
  quick. `hunpin` removes it.
- **Notifications**: `delivery = "system"` goes through `notify-send`, and dunst's `[herdr]` rule
  plays the PDA chime. A shared stack tag keeps only the latest popup. `claude/hooks/notify-stop.sh`
  stays quiet inside herdr, so there is one chime. herdr doesn't notify for the active tab.

## Built-in alternatives

| Feature               | Built in                                         | What you lose                                        |
| --------------------- | ------------------------------------------------ | ---------------------------------------------------- |
| Session names         | `terminal_title_stripped` (Claude's own title)   | It doesn't update as the work moves on               |
| Newest first, ages    | `agent_panel_sort = "priority"`                  | Recency and ages; sessions needing you come first    |
| Repo and branch       | `branch` on workspace rows                       | Most of it, if all agents share one workspace        |
| Finding old sessions  | `claude --resume`, then `ctrl+a`                 | Jumping to open herdr panes                          |
| Archiving             | None found                                       |                                                      |
| Notification sound    | `[ui.sound]` with an mp3 `path`                  | Popups queue without the dunst rule                  |

To run without the service, set `agent_panel_sort = "priority"` under `[ui]`, use the row below, then
run `systemctl --user disable --now herdr-claude-labels` on each machine that hosts sessions:

```toml
claude = [["state_icon", "terminal_title_stripped"], [{ token = "$repo", fg = "#7aa2f7" }, { token = "$branch", dim = true }]]
```

## Setting up a machine

Hosts sessions:

```sh
ln -sfn ~/.dotfiles/scripts/cs ~/.local/bin/cs
u=~/.config/systemd/user/herdr-claude-labels.service
[ -e $u ] || ln -s ~/.dotfiles/.config/systemd/user/herdr-claude-labels.service $u
systemctl --user daemon-reload
systemctl --user enable --now herdr-claude-labels
herdr integration status   # claude should be "current"
herdr plugin install robbyrussell/herdr-ohmyzsh
```

Views them: link `~/.config/herdr` and `~/.config/dunst` to this repo, then `dunstctl reload`.
