# Created by `pipx` on 2024-08-05 17:18:39
set PATH $PATH /Users/salvacastro/.local/bin

set REQUESTS_CA_BUNDLE /Users/salvacastro/.mac-ca-roots

set EDITOR nvim

starship init fish | source

#export GPG_TTY={$TTY}

set -gx GPG_TTY (tty)

set -gx LANG en_US.UTF-8
set -gx LC_ALL en_US.UTF-8

test -f ~/.config/fish/secrets.fish; and source ~/.config/fish/secrets.fish

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end
set -gx LANG en_US.UTF-8
set -gx LC_ALL en_US.UTF-8
