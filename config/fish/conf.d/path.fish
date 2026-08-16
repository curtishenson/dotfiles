# PATH, defined entirely here so it is reproducible from this repo.
#
# `fish_add_path` writes to whatever scope fish_user_paths already occupies,
# creating it UNIVERSAL if unset — which puts PATH in fish_variables, machine
# state no config file records. `-g` pins each entry global-and-exported.
#
# A global fish_user_paths shadows the universal one, so this file wins even
# on a machine whose fish_variables still holds stale entries. Clear those once
# per machine, by hand, when deploying:
#
#     set -Ue fish_user_paths
#
# Do NOT put that erase in this file. Universal variables are shared between
# running fish instances, so a shell started with this config would wipe the
# store out from under every other open shell — including one running a
# different config. Entries that live only in fish_variables and in no config
# file (as /opt/homebrew/bin once did here) are lost permanently that way.

set -gx PNPM_HOME $HOME/Library/pnpm

# One call, highest precedence first. (Separate calls would each prepend and
# reverse this list.) Nonexistent directories are skipped silently, so entries
# for software not installed on a given machine are harmless.
fish_add_path -g $PNPM_HOME \
    $HOME/.composer/vendor/bin \
    /Applications/Obsidian.app/Contents/MacOS \
    $HOME/.antigravity/antigravity/bin \
    /opt/homebrew/bin
