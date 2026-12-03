# Main Zsh configuration (Linux & macOS)
# Symlinked from ~/.zshrc -> ~/.dotfiles/zshrc

DOTFILES_DIR="${${(%):-%x}:A:h}"

# 1. Powerlevel10k instant prompt (must stay near the top of zshrc).
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# 2. Core options & PATH.
setopt interactivecomments
typeset -U path fpath
path=("$HOME/.local/bin" "$HOME/bin" $path)
[[ -d "$HOME/.zsh/completion" ]] && fpath=("$HOME/.zsh/completion" $fpath)

# 3. Core plugins (cloned into .plugins/ by install.sh).
if [[ -f "$DOTFILES_DIR/.plugins/zsh-defer/zsh-defer.plugin.zsh" ]]; then
  source "$DOTFILES_DIR/.plugins/zsh-defer/zsh-defer.plugin.zsh"
else
  zsh-defer() { "$@"; }
fi

[[ -f "$DOTFILES_DIR/.plugins/powerlevel10k/powerlevel10k.zsh-theme" ]] && \
  source "$DOTFILES_DIR/.plugins/powerlevel10k/powerlevel10k.zsh-theme"
[[ -f "$DOTFILES_DIR/p10k.zsh" ]] && source "$DOTFILES_DIR/p10k.zsh"

# 4. Zsh modules (zsh/*.zsh).
for _cfg in "$DOTFILES_DIR"/zsh/*.zsh(N); do
  source "$_cfg"
done

# 5. Optional local configuration.
for _cfg in "${XDG_CONFIG_HOME:-$HOME/.config}"/zsh/conf.d/*.zsh(N); do
  source "$_cfg"
done
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# 6. Syntax highlighting (must load last).
if [[ -f "$DOTFILES_DIR/.plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  zsh-defer source "$DOTFILES_DIR/.plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

unset _cfg
