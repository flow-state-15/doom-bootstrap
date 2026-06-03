#!/usr/bin/env bash
set -euo pipefail

echo "==> Doom Emacs Bootstrap - WSL2 + Ubuntu - Option A"

echo "-> Updating system..."
sudo apt update && sudo apt upgrade -y

echo "-> Installing build dependencies and tools..."
sudo apt install -y \
  git ripgrep fd-find build-essential \
  libgccjit-13-dev libgtk-3-dev libgnutls28-dev \
  shellcheck markdown

echo "-> Installing Emacs..."
sudo apt install -y emacs

# Note: For bleeding-edge native-comp, user can later compile from source.
# Current Ubuntu packages have decent native-comp support on 24.04+.

# 2. Fonts
echo "-> Installing fonts..."
sudo apt install -y fonts-noto-color-emoji
mkdir -p ~/.local/share/fonts

curl -fL -o ~/.local/share/fonts/SymbolsNerdFontMono-Regular.ttf \
  "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/SymbolsNerdFontMono.zip" || true

fc-cache -fv

# 3. Doom Emacs
DOOM_DIR="$HOME/.config/emacs"
PERSONAL_DOOM_DIR="$HOME/.config/doom"
REPO_DOOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/doom"

echo "-> Setting up Doom Emacs..."
if [ ! -d "$DOOM_DIR" ]; then
  git clone --depth 1 https://github.com/doomemacs/doomemacs "$DOOM_DIR"
fi

mkdir -p "$(dirname "$PERSONAL_DOOM_DIR")"
ln -sfn "$REPO_DOOM_DIR" "$PERSONAL_DOOM_DIR"

# Add to shell configs
for rcfile in ~/.bashrc ~/.zshrc; do
  if [ -f "$rcfile" ]; then
    if ! grep -q '.config/emacs/bin' "$rcfile"; then
      {
        echo ''
        echo '# Doom Emacs'
        echo 'export PATH="$HOME/.config/emacs/bin:$PATH"'
        echo 'export DOOMDIR="$HOME/.config/doom"'
      } >> "$rcfile"
    fi
  fi
done

source ~/.bashrc 2>/dev/null || source ~/.zshrc 2>/dev/null || true

# 4. Install & sync
echo "-> Running doom install & sync..."
"$DOOM_DIR/bin/doom" install
"$DOOM_DIR/bin/doom" env
"$DOOM_DIR/bin/doom" sync

echo ""
echo "==> Installation complete on WSL2!"
echo "Run Emacs with: emacs or emacs -nw"
echo ""
echo "Recommended: Run 'M-x doom/doctor' after first launch."
