source ~/.config/fish/alias.fish

set -gx EDITOR nvim

# Machine-specific settings (AWS profile, secrets) — gitignored, optional.
test -f $__fish_config_dir/local.fish; and source $__fish_config_dir/local.fish

# Everything else lives in conf.d/ — see AGENTS.md. Installers that append to
# this file should have their block moved there.
