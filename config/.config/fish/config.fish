# fish shell
if not contains -- $HOME/.local/bin $PATH
    set -gx PATH $HOME/.local/bin $PATH
end

if status is-interactive
    zoxide init --cmd cd fish | source
    fzf --fish | source
end
