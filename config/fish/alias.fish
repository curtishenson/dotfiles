# Re-exec rather than re-source: sourcing config.fish alone skips conf.d/
# and re-runs alias definitions on top of the existing ones.
alias reload='exec fish'

# apps... but better
alias vim=nvim

# Modern replacements, only when installed. Interactive-only so scripts that
# expect the stock commands keep them. (cd → zoxide is in conf.d/zoxide.fish.)
if status is-interactive
    if command -q eza
        # =auto is required: bare --icons/--hyperlink take an optional value
        # and would swallow a following path argument.
        alias ls="eza --icons=auto --group-directories-first"
        alias l="eza -la --icons=auto --group-directories-first --hyperlink=auto"
        alias ll="eza -l --icons=auto --group-directories-first --hyperlink=auto"
        alias lt="eza --tree --level=2 --icons=auto"
    else
        alias l='ls -la'
        alias ll='ls -l'
    end
    command -q btop; and alias top=btop
    command -q bat;  and alias cat="bat --style=plain"
    command -q rg;   and alias grep=rg
    command -q fd;   and alias find=fd
    command -q dust; and alias du=dust
end

# git
abbr -a gs    git status -sb
abbr -a ga    git add
abbr -a gc    git commit -m
abbr -a gca   git commit --amend
abbr -a gco   git checkout
abbr -a gpush git push
abbr -a gpull git pull
abbr -a gf    git fetch
alias wip="git add . && git commit -m 'wip'"

# php
alias cu="composer update"
alias cr="composer require"
alias ci="composer install"
alias ca="composer audit"
alias ddcu="ddev composer update"
alias ddcr="ddev composer require"
alias ddci="ddevcomposer install"
alias ddca="ddevcomposer audit"

# ls extras (l/ll/lt are eza helpers above when eza is installed)
alias la='ls -a'
alias lla='ls -la'

# folders
alias ..='cd ..'
alias sites='cd ~/kraftwerk/sites'

# laravel
alias art='php artisan'

# Fast open
alias o="open ."

# Zed
alias zed='zed "`pwd`"'

# IP addresses
alias ip="curl ifconfig.me/ip ; echo"
alias localip="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"
