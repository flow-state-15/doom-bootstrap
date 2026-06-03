#!/usr/bin/env bash
set -euo pipefail

echo "==> Doom Emacs Bootstrap - macOS (Apple Silicon)"
echo "    This sets up a WORKING EDITOR (Emacs + Doom + config + fonts + base tools)."
echo "    Per-language tooling (LSP servers, formatters, Node, etc.) is documented"
echo "    in DEPENDENCIES.md and installed by you as needed."
echo ""

echo "-> Installing Xcode Command Line Tools (if needed)..."
xcode-select --install 2>/dev/null || true

echo "-> Updating Homebrew..."
brew update

echo "-> Installing base tools..."
brew install \
  git ripgrep fd coreutils \
  cmake libtool \
  sqlite libxml2 \
  shfmt sbcl shellcheck discount

echo "-> Installing Emacs Plus (native-comp)..."
brew tap d12frosted/emacs-plus
brew install emacs-plus@30 || true

echo "-> Creating Emacs.app alias in /Applications..."
osascript -e '
  tell application "Finder"
    make alias file to POSIX file "/opt/homebrew/opt/emacs-plus@30/Emacs.app" \
      at POSIX file "/Applications" with properties {name:"Emacs.app"}
  end tell
' 2>/dev/null || true

echo "-> Installing fonts (Symbols Nerd Font)..."
brew install --cask font-symbols-only-nerd-font || true

# Doom Emacs
DOOM_DIR="$HOME/.config/emacs"
PERSONAL_DOOM_DIR="$HOME/.config/doom"
REPO_DOOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/doom"

echo "-> Installing Doom Emacs..."
if [ ! -d "$DOOM_DIR" ]; then
  git clone --depth 1 https://github.com/doomemacs/doomemacs "$DOOM_DIR"
fi

# Symlink the personal config from this repo. If a real dir/file already exists
# there, back it up so we don't create a nested symlink inside it.
mkdir -p "$(dirname "$PERSONAL_DOOM_DIR")"
if [ -e "$PERSONAL_DOOM_DIR" ] && [ ! -L "$PERSONAL_DOOM_DIR" ]; then
  backup="${PERSONAL_DOOM_DIR}.bak.$(date +%Y%m%d%H%M%S)"
  echo "   Existing $PERSONAL_DOOM_DIR found; backing up to $backup"
  mv "$PERSONAL_DOOM_DIR" "$backup"
fi
ln -sfn "$REPO_DOOM_DIR" "$PERSONAL_DOOM_DIR"

# Shell env (zsh is the macOS default)
if ! grep -q '.config/emacs/bin' ~/.zshrc 2>/dev/null; then
  {
    echo ''
    echo '# Doom Emacs'
    echo 'export PATH="$HOME/.config/emacs/bin:$PATH"'
    echo 'export DOOMDIR="$HOME/.config/doom"'
  } >> ~/.zshrc
fi

# Install packages for our config, then snapshot env for GUI Emacs.
# (Config is already symlinked, so 'doom sync' is the right entry point.)
echo "-> Running doom sync (installs packages; first run takes a while)..."
"$DOOM_DIR/bin/doom" sync
"$DOOM_DIR/bin/doom" env

cat <<'EOF'

==> Base installation complete on macOS.

Next steps:
  1. Open a new shell (or 'source ~/.zshrc') so PATH/DOOMDIR are set.
  2. Launch Emacs:  open -a Emacs   (or  emacs -nw)
  3. Run  M-x doom/doctor  to check health.

IMPORTANT - language tooling is NOT installed yet:
  * Your JS/TS/JSON/YAML stack needs Node (see DEPENDENCIES.md, section 0).
  * After installing any tool, run 'doom env' so GUI Emacs can find it.
  * See DEPENDENCIES.md for per-language servers/formatters.
EOF
