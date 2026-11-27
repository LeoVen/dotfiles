# fpath additions: must come before compinit
zinit ice as'completion'; zinit snippet https://raw.githubusercontent.com/rust-lang/cargo/master/src/etc/_cargo

mkdir -p ~/.zfunc
fpath=(~/.zfunc $fpath)

if command -v rustup >/dev/null 2>&1 && [ ! -f ~/.zfunc/_rustup ]; then
  rustup completions zsh > ~/.zfunc/_rustup
fi

fpath=("$HOME/.docker/completions" $fpath)

if command -v kubectl >/dev/null 2>&1 && [ ! -f ~/.zfunc/_kubectl ]; then
  kubectl completion zsh > ~/.zfunc/_kubectl
fi

if command -v xcodes >/dev/null 2>&1 && [ ! -f ~/.zfunc/_xcodes ]; then
  xcodes --generate-completion-script > ~/.zfunc/_xcodes
fi

autoload -Uz compinit
zcompdump_stale=(${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24))
if (( ${#zcompdump_stale} )); then
  compinit
  touch ${ZDOTDIR:-$HOME}/.zcompdump
else
  compinit -C
fi
unset zcompdump_stale

zinit cdreplay -q

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# OpenTofu
autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /opt/homebrew/bin/tofu tofu

