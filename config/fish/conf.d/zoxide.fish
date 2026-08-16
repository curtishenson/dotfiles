# zoxide replaces cd with a frecency-ranked jumper; `--cmd cd` names the
# function cd (and cdi for interactive picking) instead of the default z/zi.
if status is-interactive; and command -q zoxide
    zoxide init fish --cmd cd | source
end
