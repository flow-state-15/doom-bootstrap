#!/usr/bin/env bash
set -euo pipefail

echo "==> Doom Emacs Bootstrap - macOS (Apple Silicon) - Option A"

# 1. System prerequisites
echo "-> Installing Xcode Command Line Tools (if needed)..."
xcode-select --install 2>/dev/null || true

echo "-> Updating Homebrew..."
brew update

echo "-> Installing base tools..."
brew install git ripgrep fd coreutils

# 2. Emacs (emacs-plus with native compilation + Doom-friendly patches)
echo "-> Installing Emacs Plus..."
brew tap d12frosted/emacs-plus
brew install emacs-plus@30

# Create nice alias in /Applications
echo "-> Creating Emacs.app alias..."
osascript -e '
  tell application "Finder"
    make alias file to POSIX file "/opt/homebrew/opt/emacs-plus@30/Emacs.app" \
      at POSIX file "/Applications" with properties {name:"Emacs.app"}
  end tell
' 2>/dev/null || true

# 3. Fonts (fixes doom doctor warnings)
echo "-> Installing fonts..."
brew install --cask font-symbols-only-nerd-font
brew install --cask font-symbols-nerd-font

mkdir -p ~/Library/Fonts
curl -fsSL -o ~/Library/Fonts/Symbola.ttf \
  "https://github.com/zhm/symbola/raw/master/Symbola.ttf" || true

# 4. CLI tools
echo "-> Installing development tools..."
brew install shellcheck markdown

# 5. Doom Emacs
DOOM_DIR="$HOME/.config/emacs"
PERSONAL_DOOM_DIR="$HOME/.config/doom"
REPO_DOOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/doom"

echo "-> Setting up Doom Emacs..."
if [ ! -d "$DOOM_DIR" ]; then
  git clone --depth 1 https://github.com/doomemacs/doomemacs "$DOOM_DIR"
fi

# Symlink personal config from this repo
mkdir -p "$(dirname "$PERSONAL_DOOM_DIR")"
ln -sfn "$REPO_DOOM_DIR" "$PERSONAL_DOOM_DIR"

# Add to shell
if ! grep -q '.config/emacs/bin' ~/.zshrc 2>/dev/null; then
  {
    echo ''
    echo '# Doom Emacs'
    echo 'export PATH="$HOME/.config/emacs/bin:$PATH"'
    echo 'export DOOMDIR="$HOME/.config/doom"'
  } >> ~/.zshrc
fi

source ~/.zshrc 2>/dev/null || true

# 6. Install & sync Doom
echo "-> Running doom install & sync..."
"$DOOM_DIR/bin/doom" install
"$DOOM_DIR/bin/doom" env
"$DOOM_DIR/bin/doom" sync

echo ""
echo "==> Installation complete!"
echo "Launch Emacs with: open -a Emacs"
echo "Or from terminal: emacs"
echo ""
echo "Next steps:"
echo "  1. Open Emacs and let it finish loading"
echo "  2. Run: M-x doom/doctor"
echo "  3. Start exploring with SPC (leader key)"
