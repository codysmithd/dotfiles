#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/codysmithd/dotfiles.git"
SCRIPT_PATH="${BASH_SOURCE[0]:-}"

if [[ -n "$SCRIPT_PATH" && -f "$SCRIPT_PATH" && -f "$(dirname "$SCRIPT_PATH")/zshrc" ]]; then
  DOTFILES_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
else
  DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
  if [[ ! -d "$DOTFILES_DIR/.git" ]]; then
    echo "⬇ Cloning dotfiles into $DOTFILES_DIR..."
    git clone "$REPO_URL" "$DOTFILES_DIR"
    _DOTFILES_REEXEC=1 exec bash "$DOTFILES_DIR/install.sh"
  fi
  exec bash "$DOTFILES_DIR/install.sh"
fi

PLUGINS_DIR="$DOTFILES_DIR/.plugins"

pull_if_clean() {
  local repo="$1"
  local label="$2"
  [[ -d "$repo/.git" ]] || return 0

  local branch
  branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
  if [[ "$branch" != "main" ]]; then
    echo "  Skipping $label (on branch '$branch', not 'main')"
    return 0
  fi
  if [[ -n "$(git -C "$repo" status --porcelain 2>/dev/null)" ]]; then
    echo "  Skipping $label (uncommitted changes)"
    return 0
  fi

  echo "⬇ Updating $label..."
  git -C "$repo" pull --ff-only || echo "⚠ Could not fast-forward $label."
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
    echo "✔ $dst (up to date)"
    return
  fi

  if [[ -e "$dst" && ! -L "$dst" ]]; then
    if ! head -n 1 "$dst" 2>/dev/null | grep -q "Managed by dotfiles installer"; then
      mv "$dst" "${dst}.bak"
      echo "  Backed up existing $dst -> ${dst}.bak"
    fi
  fi

  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "✔ Linked $dst -> $src"
}

ensure_plugin() {
  local name="$1"
  local url="$2"
  local target="$PLUGINS_DIR/$name"

  if [[ -d "$target/.git" ]]; then
    git -C "$target" pull --ff-only --quiet 2>/dev/null || true
    echo "✔ Plugin $name (up to date)"
  else
    echo "⬇ Cloning $name..."
    mkdir -p "$PLUGINS_DIR"
    git clone --depth=1 "$url" "$target"
  fi
}

install_fonts() {
  local font_src="$DOTFILES_DIR/fonts"
  [[ -d "$font_src" ]] || return 0

  local dest_dir
  case "$(uname -s)" in
    Darwin) dest_dir="$HOME/Library/Fonts" ;;
    Linux)  dest_dir="$HOME/.local/share/fonts" ;;
    *)      echo "⚠ Skipping fonts on unsupported OS: $(uname -s)"; return 0 ;;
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
    echo "✔ Installed $copied font(s) to $dest_dir"
    if [[ "$(uname -s)" == "Linux" ]] && command -v fc-cache >/dev/null 2>&1; then
      fc-cache -f "$dest_dir"
    fi
  else
    echo "✔ Fonts (up to date)"
  fi
}

echo "==> Installing dotfiles ($DOTFILES_DIR)"
ensure_plugin "powerlevel10k" "https://github.com/romkatv/powerlevel10k.git"
ensure_plugin "zsh-defer" "https://github.com/romkatv/zsh-defer.git"
ensure_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting.git"

install_fonts
link_file "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/p10k.zsh" "$HOME/.p10k.zsh"

echo "✔ Done!"
