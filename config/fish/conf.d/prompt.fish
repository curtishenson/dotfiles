# Prompt. oh-my-posh
# Homebrew prefix is hardcoded deliberately — `(brew --prefix)` forks a
# subprocess on every interactive shell. Change to /usr/local on Intel.
if status is-interactive
    oh-my-posh init fish --config /opt/homebrew/opt/oh-my-posh/themes/catppuccin_mocha.omp.json | source
end
