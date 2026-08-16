# fish

Deploys to `~/.config/fish`. Documents only the deviations from a stock fish
setup.

## Set up a new machine

`bin/install` symlinks this folder into place, seeds `local.fish` from the
example, and can set fish as the login shell. One step is left to do by hand,
from a fish prompt:

```fish
set -Ue fish_user_paths            # once — clears fish's own PATH store
```

It stays manual because a universal erase reaches every running fish; see
Gotchas. Then fill in `AWS_PROFILE` and `TS_AUTHKEY` in `local.fish`.

## Common tasks

| To do this | Edit |
|---|---|
| Add a PATH entry | `conf.d/path.fish` — not `fish_add_path` at the prompt |
| Add an alias or abbreviation | `alias.fish` |
| Add a multi-line function | `functions/<name>.fish` |
| Set a secret or per-machine value | `local.fish` (gitignored) |
| Relocate a block an installer appended | `config.fish` → new file in `conf.d/` |

Reload with `reload` (aliased to `exec fish`).

## Layout

- `config.fish` — short. `EDITOR`, sources `alias.fish` and `local.fish`.
- `alias.fish` — aliases and abbreviations.
- `conf.d/*.fish` — auto-sourced alphabetically, before `config.fish`.
- `local.fish` — gitignored, machine-specific.
- `fish_variables` — gitignored; fish rewrites it.

`functions/` is empty; add `<name>.fish` there for multi-line functions and
fish autoloads it lazily.

Only hand-maintained files are tracked. Anything a tool generates —
completions, lockfiles, compiled plugin output — stays out.

## Decisions

**PATH is global, not universal.** Stock fish keeps PATH in the universal
`fish_user_paths`, stored in `fish_variables` — machine state no config file
records. Instead `conf.d/path.fish` declares every entry with
`fish_add_path -g`, rebuilding PATH from the repo each shell. It is one call
with arguments in precedence order; each call prepends, so splitting it
reverses the list.

**`local.fish` is not a fish convention.** `config.fish` sources it if present.
`AWS_PROFILE` is there because a hardcoded profile fails with `ProfileNotFound`
elsewhere; `TS_AUTHKEY` because it is a credential.

**Installer output goes in `conf.d/`.** OrbStack, pnpm, Antigravity and Vite+
append to `config.fish`; each lives in its own `conf.d/` file instead, so they
stay reviewable and don't conflict on reinstall.

**`cd` is zoxide** (`conf.d/zoxide.fish`), via `zoxide init fish --cmd cd` —
it's a generated function, not an alias, so it lives outside `alias.fish`.
Other modern-tool aliases (eza, btop, rg, fd, dust) are in `alias.fish`,
guarded by `command -q` and interactive-only so scripts keep stock commands.

**Prompt is oh-my-posh** (`conf.d/prompt.fish`), with a literal homebrew path —
`(brew --prefix)` would fork a subprocess every shell.

**`alias.fish` is sourced explicitly** rather than living in `conf.d/`, so it
also loads for non-interactive shells.

**Theme is catppuccin mocha**, in `conf.d/fish_frozen_theme.fish`. Fish
generated that file and `fish_config` rewrites it, but it holds the real
colors — don't duplicate them into a `themes/*.theme`.

## Gotchas

- Fish has no `export`: `set -gx` exports, `-U` is universal, `-l` local. Don't
  `set -U` anything this repo owns; reserve it for fish's own state.
- `set -Ue fish_user_paths` must stay a manual step. Universal variables are
  shared between running fish instances, so an erase in a config file reaches
  unrelated shells, and entries existing only in `fish_variables` are lost.
- Running `fish_add_path` at the prompt writes a universal entry this config
  shadows — it appears to work, then vanishes on another machine.
- Don't test a candidate config with `XDG_CONFIG_HOME=… fish`. It is not
  isolation: if the path fails to expand, fish falls back to `~/.config/fish`
  and universal writes hit the live store. Use a VM, or read the diff.
- Interactive-only setup goes inside `status is-interactive`; plain env vars
  stay outside so scripts get them.
