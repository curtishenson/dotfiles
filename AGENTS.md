# Dotfiles

macOS. Login shell is fish; there is no `.zshrc` and `~/.oh-my-zsh` is orphaned.

Layout: `home/` → `~`, `config/` → `~/.config`, `claude/` → `~/.claude`.

`home/Brewfile` → `~/Brewfile`, so `brew bundle` finds it with no `--file`.

## Secrets

- Never commit a credential. Check the diff for tokens before committing.
- Secrets and machine-specific values go in gitignored files, with a committed
  `*.example` template alongside.
- Config that must reference a secret uses an env-var placeholder.
- Never copied here: SSH private keys, shell histories.

`bin/install` deploys those three folders as symlinks; `bin/lib/common.sh`
holds the linking helpers and `bin/install-claude-code` the Claude Code half.

## Editing

Edit here — deployed files are symlinks back to this repo, so a change is live
immediately. A new file is picked up on the next `bin/install` run.

`bin/install` deploys what `git ls-files` reports, minus `README.md`,
`*.example` and `claude/skills*`. So a file is deployed once committed, and
`.gitignore` decides what stays machine-local — there is no second list to
keep in sync. Machine-specific files are seeded from their `*.example` as real
copies, not links.

Skills are not ours to deploy: the `skills` CLI owns `~/.claude/skills`, and
`claude/skills.txt` is the committed record of which sources to reinstall.

Tool folders may have their own `README.md` documenting deviations from a stock
install of that tool, and how to manage them — `config/fish/README.md` is the
detailed one. **Read it before changing that folder**, and update it in the
same commit as the change. Keep this file in sync too when paths or
repo-wide conventions change.

Anything specific to one tool belongs in that tool's README, not here.
