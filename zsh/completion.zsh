# Completion & basic cross-platform shell ergonomics

autoload -Uz compinit
compinit -C

# Select tab completions via an interactive menu.
zstyle ':completion:*' menu select

# Colorized ls on macOS and Linux.
if [[ "$OSTYPE" == darwin* ]]; then
  alias ls='ls -G'
else
  alias ls='ls --color=auto'
fi
