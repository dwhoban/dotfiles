fish_add_path /opt/homebrew/bin
fish_add_path /opt/homebrew/sbin


if status is-interactive
    mise activate fish | source
else
    mise activate fish --shims | source
end


source ~/.orbstack/shell/init2.fish 2>/dev/null || :

starship init fish | source

zoxide init fish | source
