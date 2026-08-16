#!/bin/bash
#
# Shared helpers for bin/install and bin/install-claude-code.
# Sourced, not run. Expects $DOTFILES to be set by the caller.

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
DIM='\033[2m'
NC='\033[0m'

step() { echo ""; echo -e "${BLUE}➜${NC} $1"; }
success() { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}⚠${NC} $1"; }
detail() { echo -e "  ${DIM}$1${NC}"; }

# Display a path with $HOME collapsed to ~.
tilde() {
    case "$1" in
        "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
        *) printf '%s' "$1" ;;
    esac
}

# Prompts read from the terminal, not stdin, so the scripts still work when
# piped (curl … | bash). With no terminal every prompt takes the safe answer:
# no, and skip on conflict.
# Tests that /dev/tty can actually be opened. A -r test is not enough: the
# device node is readable in contexts where opening it still fails.
has_tty() { { : </dev/tty; } 2>/dev/null; }

# confirm "Question?" — yes only on an explicit y.
confirm() {
    local reply
    has_tty || return 1
    printf '%s [y/N] ' "$1"
    read -r reply </dev/tty || return 1
    case "$reply" in [Yy]*) return 0 ;; *) return 1 ;; esac
}

# --- Symlinking -------------------------------------------------------------
#
# Files are linked one by one rather than a directory at a time, so unmanaged
# files already living in ~/.config/fish, ~/.claude and friends survive.

# ask | overwrite | backup | skip. Set to a policy to stop asking; the
# uppercase answers at the conflict prompt set it for the rest of the run.
LINK_POLICY="${LINK_POLICY:-ask}"

BACKUP_ROOT=""
LINKED=0
REPLACED=0
SKIPPED=0

# Sets BACKUP_ROOT, once per run. Deliberately not echoed for use in a
# command substitution: that would run it in a subshell, losing the assignment
# and giving every backup its own timestamped directory.
backup_root() {
    if [ -z "$BACKUP_ROOT" ]; then
        BACKUP_ROOT="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
        mkdir -p "$BACKUP_ROOT"
    fi
}

# Move something aside, keeping its path relative to ~ so that two files with
# the same name (~/.claude/settings.json, ~/.config/zed/settings.json) do not
# collide in the backup.
back_up() {
    local victim="$1" bak
    backup_root
    bak="$BACKUP_ROOT/${victim#"$HOME"/}"
    mkdir -p "$(dirname "$bak")"
    mv "$victim" "$bak"
}

# Sets CONFLICT_CHOICE. A global rather than a return value because the
# uppercase answers also update LINK_POLICY, which a subshell could not do.
CONFLICT_CHOICE=""
ask_conflict() {
    local dest="$1" reply what

    if ! has_tty; then
        CONFLICT_CHOICE=skip
        return
    fi

    if [ -L "$dest" ] && [ -d "$dest" ]; then
        what="whole folder linked to $(readlink "$dest")"
    elif [ -L "$dest" ]; then
        what="symlink → $(readlink "$dest")"
    elif [ -d "$dest" ]; then
        what="directory"
    else
        what="file"
    fi

    while true; do
        echo ""
        echo -e "  ${YELLOW}$(tilde "$dest")${NC} already exists ($what)"
        printf '  [o]verwrite  [b]ackup  [s]kip  — uppercase applies to all remaining: '
        read -r reply </dev/tty || reply=s
        case "$reply" in
            o) CONFLICT_CHOICE=overwrite; return ;;
            b) CONFLICT_CHOICE=backup; return ;;
            s | "") CONFLICT_CHOICE=skip; return ;;
            O) LINK_POLICY=overwrite; CONFLICT_CHOICE=overwrite; return ;;
            B) LINK_POLICY=backup; CONFLICT_CHOICE=backup; return ;;
            S) LINK_POLICY=skip; CONFLICT_CHOICE=skip; return ;;
        esac
    done
}

# Parent directories that are themselves symlinks, and the ones already
# declined, so each is dealt with once rather than per file inside it.
DECLINED_PARENTS=""

# A whole-folder symlink — ~/.config/fish → ~/old-dotfiles/fish, as stow and
# older dotfiles setups leave behind — is a trap: every path below it resolves
# into that other folder, so writing a file there would edit someone else's
# repo and deploy into a directory this one does not own. Replace the link with
# a real directory first, and ask before doing it.
#
# Returns 1 when the caller should leave this file alone.
resolve_parents() {
    local dest="$1" root="$2" rel cur part

    # Only walk paths that really sit under root; otherwise there is no
    # ancestor chain to check and the loop below would build nonsense.
    case "$dest" in "$root"/*) ;; *) return 0 ;; esac
    rel="${dest#"$root"/}"
    cur="$root"

    while case "$rel" in */*) true ;; *) false ;; esac; do
        part="${rel%%/*}"
        rel="${rel#*/}"
        cur="$cur/$part"

        case "$DECLINED_PARENTS" in *"|$cur|"*) return 1 ;; esac
        [ -L "$cur" ] || continue

        CONFLICT_CHOICE="$LINK_POLICY"
        [ "$CONFLICT_CHOICE" = ask ] && ask_conflict "$cur"

        case "$CONFLICT_CHOICE" in
            skip)
                detail "skipped   $(tilde "$cur")/ and everything below it"
                DECLINED_PARENTS="$DECLINED_PARENTS|$cur|"
                SKIPPED=$((SKIPPED + 1))
                return 1
                ;;
            backup)
                back_up "$cur"
                detail "backed up $(tilde "$cur")/"
                ;;
            overwrite)
                # -f, never -rf: this removes the link and leaves the folder it
                # pointed at untouched.
                rm -f "$cur"
                detail "unlinked  $(tilde "$cur")/"
                ;;
        esac
        mkdir -p "$cur"
        REPLACED=$((REPLACED + 1))
    done
    return 0
}

# link_file <source in repo> <destination> [destination root]
link_file() {
    local src="$1" dest="$2" root="${3:-$HOME}"

    if [ ! -e "$src" ] && [ ! -L "$src" ]; then
        warn "not in repo, skipping: $src"
        return
    fi

    # Already ours — nothing to do, and nothing to ask about.
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        LINKED=$((LINKED + 1))
        return
    fi

    resolve_parents "$dest" "$root" || return 0

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        CONFLICT_CHOICE="$LINK_POLICY"
        [ "$CONFLICT_CHOICE" = ask ] && ask_conflict "$dest"

        case "$CONFLICT_CHOICE" in
            skip)
                detail "skipped   $(tilde "$dest")"
                SKIPPED=$((SKIPPED + 1))
                return
                ;;
            backup)
                back_up "$dest"
                detail "backed up $(tilde "$dest")"
                ;;
            overwrite)
                # A file or a symlink needs no clearing: the ln -sfn below
                # swaps it in one step, with no moment where the destination is
                # missing if this is interrupted.
                #
                # A real directory where the repo has a file is the one shape
                # that has to go first, and it is moved rather than deleted.
                # Overwrite means "replace what I manage"; everything inside
                # such a directory is by definition unmanaged, and an rm -rf
                # here would take it all — silently, and for a whole run at a
                # time once O has set the policy.
                if [ -d "$dest" ] && [ ! -L "$dest" ]; then
                    back_up "$dest"
                    warn "$(tilde "$dest") is a directory, not a file — backed up rather than deleted"
                fi
                ;;
        esac
        REPLACED=$((REPLACED + 1))
    else
        LINKED=$((LINKED + 1))
    fi

    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"
}

# The set of files a repo folder deploys. git is the authority so .gitignore
# is honoured for free and this never drifts from it; the find fallback exists
# only for a tarball download.
tracked_files() {
    local sub="$1"
    # --show-toplevel, not --git-dir: an unpacked tarball sitting anywhere
    # inside some other checkout would otherwise query that outer repo, which
    # knows nothing about these paths and would silently deploy nothing.
    # quotepath=off keeps non-ASCII filenames from coming back C-quoted.
    if [ "$(git -C "$DOTFILES" rev-parse --show-toplevel 2>/dev/null)" = "$DOTFILES" ]; then
        git -C "$DOTFILES" -c core.quotepath=off ls-files -- "$sub"
    else
        (cd "$DOTFILES" && find "$sub" \( -type f -o -type l \) -print | sort)
    # READMEs and *.example files document the repo rather than configure a
    # tool, and claude/skills* is the skills CLI's business — see skills.txt.
    fi | grep -vE '(^|/)README\.md$|\.example$|(^|/)\.DS_Store$|^claude/skills'
}

# deploy_tree <repo folder> <destination root>
deploy_tree() {
    local sub="$1" destroot="$2" f rel
    while IFS= read -r f; do
        [ -n "$f" ] || continue
        rel="${f#"$sub"/}"
        # Anchored at ~, not at destroot, so that ~/.config and ~/.claude are
        # themselves checked for being whole-folder links.
        link_file "$DOTFILES/$f" "$destroot/$rel" "$HOME"
    done <<EOF
$(tracked_files "$sub")
EOF
}

link_summary() {
    success "$LINKED linked, $REPLACED replaced, $SKIPPED skipped"
    [ -n "$BACKUP_ROOT" ] && detail "backups in $(tilde "$BACKUP_ROOT")"
    return 0
}
