# Background dotfiles updates (runs after prompt draw via zsh-defer).

_dotfiles_auto_update() {
  [[ -o interactive ]] || return 0
  local stamp="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/last_update"
  if [[ -f "$stamp" ]]; then
    zmodload -F zsh/stat b:zstat 2>/dev/null || return 0
    zmodload -F zsh/datetime p:EPOCHSECONDS 2>/dev/null || return 0
    local -A s
    zstat -H s "$stamp" 2>/dev/null || return 0
    (( EPOCHSECONDS - s[mtime] < ${DOTFILES_UPDATE_INTERVAL:-900} )) && return 0
  fi
  mkdir -p "${stamp:h}" && touch "$stamp"
  ( "${DOTFILES_INSTALLER:-$DOTFILES_DIR/install.sh}" </dev/null &>/dev/null ) &!
}

zsh-defer _dotfiles_auto_update
