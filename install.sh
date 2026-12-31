#!/usr/bin/env bash
set -euo pipefail

# Always run from the dotfiles repository root containing this script.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

backup() {
  [ -e "$1" ] || return 0
  local bak="$1.bak.$(date +%Y%m%d%H%M%S)"
  mv "$1" "$bak"
  echo "    backed up $1 -> $bak"
}

clone_if_missing() {
  local repo="$1" dest="$2"
  if [ ! -d "$dest/.git" ]; then
    mkdir -p "$(dirname "$dest")"
    git clone --depth=1 "$repo" "$dest"
  fi
}

# ============================================================================ #

echo "==> Installing Homebrew..."
if ! command -v brew >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | /bin/bash
fi

# Make brew available in this script process (Apple Silicon / Intel).
if ! command -v brew >/dev/null 2>&1; then
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Error: Homebrew is not installed. See https://brew.sh" >&2
  exit 1
fi

echo "==> Installing packages from Brewfile..."
brew bundle install --file="$SCRIPT_DIR/Brewfile"

echo "==> Installing radian and nvm..."
if [ ! -x "$HOME/.local/bin/radian" ]; then
  pipx install radian
fi
pipx ensurepath

if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | NVM_DIR="$HOME/.nvm" PROFILE=/dev/null bash
fi

echo "==> Configuring zsh..."
clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
clone_if_missing https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM_DIR/themes/powerlevel10k"
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
clone_if_missing https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM_DIR/plugins/zsh-completions"
clone_if_missing https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM_DIR/plugins/fzf-tab"
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
backup "$HOME/.zshrc"
cp "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
backup "$HOME/.p10k.zsh"
cp "$SCRIPT_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

echo "==> Configuring kitty..."
backup "$HOME/.config/kitty"
mkdir -p "$HOME/.config/kitty"
cp "$SCRIPT_DIR/.config/kitty/kitty.conf" \
   "$SCRIPT_DIR/.config/kitty/current-theme.conf" \
   "$SCRIPT_DIR/.config/kitty/light-theme.auto.conf" \
   "$HOME/.config/kitty/"

echo "==> Configuring nvim..."
backup "$HOME/.config/nvim"
mkdir -p "$HOME/.config"
cp -R "$SCRIPT_DIR/.config/nvim" "$HOME/.config/nvim"

echo "==> Configuring R..."
mkdir -p "$HOME/R"
cp "$SCRIPT_DIR/R/.Rprofile" "$SCRIPT_DIR/R/.Renviron" "$SCRIPT_DIR/R/Makevars" "$HOME/R/"

echo "==> Configuring tmux + plugins..."
mkdir -p "$HOME/.tmux/plugins"
clone_if_missing https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
backup "$HOME/.tmux.conf"
cp "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"

# User config and themes for tmux-powerline.
backup "$HOME/.config/tmux-powerline"
mkdir -p "$HOME/.config/tmux-powerline/themes"
cp -R "$SCRIPT_DIR/.config/tmux-powerline/." "$HOME/.config/tmux-powerline/"

# Install all plugins listed in ~/.tmux.conf (tpm, catppuccin, tmux-powerline, ...).
"$HOME/.tmux/plugins/tpm/bin/install_plugins"

echo "==> Configuring yazi..."
backup "$HOME/.config/yazi"
mkdir -p "$HOME/.config"
cp -R "$SCRIPT_DIR/.config/yazi" "$HOME/.config/yazi"

echo "==> Configuring defi..."
mkdir -p "$HOME/.config/defi"
cp "$SCRIPT_DIR/.config/defi/config.toml" "$HOME/.config/defi/config.toml"

echo "==> Configuring herdr..."
mkdir -p "$HOME/.config/herdr"
backup "$HOME/.config/herdr/config.toml"
cp "$SCRIPT_DIR/.config/herdr/config.toml" "$HOME/.config/herdr/config.toml"

echo "Done. Restart your terminal or run: exec zsh"
