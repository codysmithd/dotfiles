# Prefix-based history search on Up/Down arrows (Linux & macOS terminals).
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^[[A" history-beginning-search-backward-end
bindkey "^[[B" history-beginning-search-forward-end
bindkey "^[OA" history-beginning-search-backward-end
bindkey "^[OB" history-beginning-search-forward-end

# History persistence & deduplication.
[[ -z "${HISTFILE:-}" ]] && HISTFILE="$HOME/.zsh_history"
(( HISTSIZE < 50000 )) && HISTSIZE=50000
(( SAVEHIST < 10000 )) && SAVEHIST=10000

setopt extended_history       # Record timestamp of command in HISTFILE.
setopt hist_expire_dups_first # Delete duplicates first when HISTFILE size exceeds HISTSIZE.
setopt hist_ignore_dups       # Ignore consecutive duplicate commands.
setopt hist_ignore_space      # Ignore commands that start with a space.
setopt hist_verify            # Show history expansion before running it.
setopt share_history          # Share command history across sessions.
