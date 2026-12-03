#!/usr/bin/env bash
set -euo pipefail

# Terminal styles (auto-disabled for non-TTY, TERM=dumb, or NO_COLOR).
RST='' BOLD='' DIM='' ITAL='' GRN='' YLW='' BLU='' CYN=''
if [[ -z "${NO_COLOR:-}" && "${TERM:-}" != dumb ]] && [[ -t 1 || -n "${FORCE_COLOR:-}" ]]; then
  RST=$'\033[0m' BOLD=$'\033[1m' DIM=$'\033[2m' ITAL=$'\033[3m'
  GRN=$'\033[32m' YLW=$'\033[33m' BLU=$'\033[34m' CYN=$'\033[36m'
fi

tilde() { case "$1" in "$HOME"/*) printf '~%s' "${1#"$HOME"}";; "$HOME") printf '~';; *) printf '%s' "$1";; esac; }
fpath() { local s; s="$(tilde "$1")"; [[ "$s" == */* ]] && printf '%s' "${DIM}${s%/*}/${RST}${CYN}${s##*/}${RST}" || printf '%s' "${CYN}${s}${RST}"; }
card()  { printf '\n%s %s  %s\n' "${DIM}╭─${RST}" "${BOLD}${BLU}$1${RST}" "${DIM}${ITAL}$(tilde "$2")${RST}"; }
row()   { printf '%s  %s %s%-6s%s  %s\n' "${DIM}│${RST}" "$1" "$DIM" "$2" "$RST" "$3"; }
note()  { printf '   %s %s%-6s%s  %s\n' "$1" "$DIM" "$2" "$RST" "$3"; }
end()   { [[ -n "${1:-}" ]] && printf '%s %s\n' "${DIM}╰─${RST}" "${BOLD}${GRN}✓${RST} ${BOLD}$1${RST}" || printf '%s\n' "${DIM}╰─${RST}"; }

REPO_URL="https://github.com/codysmithd/dotfiles.git"
SCRIPT_PATH="${BASH_SOURCE[0]:-}"

if [[ -n "$SCRIPT_PATH" && -f "$SCRIPT_PATH" && -f "$(dirname "$SCRIPT_PATH")/zshrc" ]]; then
  DOTFILES_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
else
  DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
  if [[ ! -d "$DOTFILES_DIR/.git" ]]; then
    note "${BOLD}${CYN}↓${RST}" "clone" "${BOLD}dotfiles${RST} ${DIM}→ $(tilde "$DOTFILES_DIR")${RST}"
    git clone --quiet "$REPO_URL" "$DOTFILES_DIR"
    _DOTFILES_REEXEC=1 exec bash "$DOTFILES_DIR/install.sh"
  fi
  exec bash "$DOTFILES_DIR/install.sh"
fi

PLUGINS_DIR="$DOTFILES_DIR/.plugins"

pull_if_clean() {
  local repo="$1"
  local label="$2"
  [[ -d "$repo/.git" ]] || return 0

  local branch before after
  branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
  if [[ "$branch" != "main" ]]; then
    note "${DIM}·${RST}" "sync" "${DIM}${label} · ${ITAL}skipped (on branch '$branch')${RST}"
    return 0
  fi
  if [[ -n "$(git -C "$repo" status --porcelain 2>/dev/null)" ]]; then
    note "${DIM}·${RST}" "sync" "${DIM}${label} · ${ITAL}skipped (uncommitted changes)${RST}"
    return 0
  fi

  before="$(git -C "$repo" rev-parse HEAD 2>/dev/null || true)"
  if git -C "$repo" pull --ff-only --quiet; then
    after="$(git -C "$repo" rev-parse HEAD 2>/dev/null || true)"
    if [[ -n "$before" && "$before" != "$after" ]]; then
      note "${BOLD}${CYN}↓${RST}" "sync" "${BOLD}${label}${RST} ${DIM}·${RST} ${CYN}updated${RST} ${DIM}${ITAL}(${before:0:7} → ${after:0:7})${RST}"
    else
      note "${GRN}✓${RST}" "sync" "${label} ${DIM}· ${ITAL}up to date${RST}"
    fi
  else
    note "${BOLD}${YLW}⚠${RST}" "sync" "${YLW}${label}${RST} ${DIM}· ${ITAL}could not fast-forward${RST}"
  fi
}

if [[ -z "${_DOTFILES_REEXEC:-}" ]]; then
  _before="$(git -C "$DOTFILES_DIR" rev-parse HEAD 2>/dev/null || true)"
  pull_if_clean "$DOTFILES_DIR" "dotfiles"
  _after="$(git -C "$DOTFILES_DIR" rev-parse HEAD 2>/dev/null || true)"
  if [[ -n "$_before" && "$_before" != "$_after" ]]; then
    _DOTFILES_REEXEC=1 exec bash "$DOTFILES_DIR/install.sh"
  fi
fi

link_file() {
  local src="$1"
  local dst="$2"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    row "${GRN}✓${RST}" "link" "$(fpath "$dst") ${DIM}· ${ITAL}up to date${RST}"
    return
  fi

  if [[ -e "$dst" && ! -L "$dst" ]]; then
    if ! head -n 1 "$dst" 2>/dev/null | grep -q "Managed by dotfiles installer"; then
      mv "$dst" "${dst}.bak"
      row "${YLW}↳${RST}" "backup" "$(fpath "$dst") ${DIM}→ $(tilde "${dst}.bak")${RST}"
    fi
  fi

  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  row "${BOLD}${GRN}✓${RST}" "link" "$(fpath "$dst") ${DIM}→ $(tilde "$src")${RST}"
}

ensure_plugin() {
  local name="$1"
  local url="$2"
  local target="$PLUGINS_DIR/$name"

  if [[ -d "$target/.git" ]]; then
    local before after
    before="$(git -C "$target" rev-parse HEAD 2>/dev/null || true)"
    git -C "$target" pull --ff-only --quiet 2>/dev/null || true
    after="$(git -C "$target" rev-parse HEAD 2>/dev/null || true)"
    if [[ -n "$before" && "$before" != "$after" ]]; then
      row "${BOLD}${CYN}↓${RST}" "plugin" "${BOLD}${name}${RST} ${DIM}·${RST} ${CYN}updated${RST} ${DIM}${ITAL}(${before:0:7} → ${after:0:7})${RST}"
    else
      row "${GRN}✓${RST}" "plugin" "${BOLD}${name}${RST} ${DIM}· ${ITAL}up to date${RST}"
    fi
  else
    mkdir -p "$PLUGINS_DIR"
    git clone --depth=1 --quiet "$url" "$target"
    row "${BOLD}${CYN}↓${RST}" "plugin" "${BOLD}${name}${RST} ${DIM}·${RST} ${CYN}cloned${RST}"
  fi
}

install_fonts() {
  local font_src="$DOTFILES_DIR/fonts"
  [[ -d "$font_src" ]] || return 0

  local dest_dir
  case "$(uname -s)" in
    Darwin) dest_dir="$HOME/Library/Fonts" ;;
    Linux)  dest_dir="$HOME/.local/share/fonts" ;;
    *)      row "${BOLD}${YLW}⚠${RST}" "fonts" "${YLW}skipped${RST} ${DIM}· ${ITAL}unsupported OS: $(uname -s)${RST}"; return 0 ;;
  esac

  mkdir -p "$dest_dir"
  local copied=0
  while IFS= read -r -d '' font; do
    local name
    name="$(basename "$font")"
    if [[ ! -f "$dest_dir/$name" ]]; then
      cp "$font" "$dest_dir/$name"
      copied=$((copied + 1))
    fi
  done < <(find "$font_src" -type f -name '*.ttf' -print0)

  if (( copied > 0 )); then
    row "${BOLD}${GRN}✓${RST}" "fonts" "${BOLD}${copied}${RST} ${GRN}installed${RST} ${DIM}→ $(tilde "$dest_dir")${RST}"
    if [[ "$(uname -s)" == "Linux" ]] && command -v fc-cache >/dev/null 2>&1; then
      fc-cache -f "$dest_dir"
    fi
  else
    row "${GRN}✓${RST}" "fonts" "${DIM}${ITAL}up to date${RST}"
  fi
}

card "dotfiles" "$DOTFILES_DIR"
ensure_plugin "powerlevel10k" "https://github.com/romkatv/powerlevel10k.git"
ensure_plugin "zsh-defer" "https://github.com/romkatv/zsh-defer.git"
ensure_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting.git"

install_fonts
link_file "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/p10k.zsh" "$HOME/.p10k.zsh"

if [[ -n "${_DOTFILES_NESTED:-}" ]]; then
  end
else
  end "Done"
fi
