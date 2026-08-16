# dotfiles

Personal macOS dotfiles. Login shell is fish.

## Layout

| Directory | Deploys to |
| --- | --- |
| `home/` | `~` |
| `config/` | `~/.config` |
| `claude/` | `~/.claude` |

## Install

```sh
git clone <this repo> ~/.dotfiles && ~/.dotfiles/bin/install
```

The repo can live anywhere; the script works out its own location. It installs
Homebrew, fish, git and node, symlinks the three folders above, then offers the
full Brewfile, fish as the login shell, and Claude Code.

Re-running is safe. Files are linked one at a time rather than a folder at a
time, so anything unmanaged already sitting in `~/.config/fish` or `~/.claude`
stays put, and each file that would be replaced is listed with a choice of
overwrite, back up, or skip — uppercase answers apply to everything remaining.
Backups go to `~/.dotfiles-backup/<timestamp>/`, keeping their original paths.

Overwrite replaces a file, never a folder of them. In the rare case where a
directory sits at a path this repo deploys a file to, everything in it is
unmanaged, so it is backed up instead of deleted and the run says so.

If a whole folder is already a symlink from an earlier setup — `~/.config/fish`
pointing into another dotfiles repo, as stow leaves it — that link is dealt
with first, since writing files through it would edit the other repo. You get
the same three choices for the link itself, and only the link is removed; the
folder it pointed at is left alone.

`bin/install-claude-code` handles Claude Code on its own and can be run
separately to refresh just `~/.claude` and the agent skills.

Two steps stay manual, and the script prints both when it finishes: clearing
fish's universal PATH store (`set -Ue fish_user_paths`, see
[config/fish/README.md](config/fish/README.md)) and relinking the herdr plugin.

## Packages

`home/Brewfile` lists taps, formulae and casks. It deploys to `~/Brewfile`, so
`brew bundle` picks it up without `--file`. It is a straight `brew bundle dump`
snapshot; editor extensions are excluded via `--no-vscode`.

```sh
brew bundle install                     # restore on a new machine
brew bundle check                       # what's missing
brew bundle dump --force --no-vscode    # refresh after installing something
```

## Agent skills

Skills come from the [`skills`](https://skills.sh) CLI, which clones each
source into `~/.agents/skills` and symlinks the chosen ones into
`~/.claude/skills`. Those symlinks are machine state, so `claude/skills.txt`
records the sources instead and `bin/install-claude-code` replays it. Refresh
that file after adding or removing a skill.

See [AGENTS.md](AGENTS.md) for editing conventions (secrets handling, per-tool
READMEs, etc.) — that file is the source of truth, written for both humans and
coding agents.
