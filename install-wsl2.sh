#!/usr/bin/env bash
set -euo pipefail

echo "==> Doom Emacs Bootstrap - WSL2 + Ubuntu"
echo "    This sets up a WORKING EDITOR (Emacs + Doom + config + fonts + base tools)."
echo "    Per-language tooling (LSP servers, formatters, Node, etc.) is documented"
echo "    in DEPENDENCIES.md and installed by you as needed."
echo ""

echo "-> Updating system..."
sudo apt update && sudo apt upgrade -y

echo "-> Installing base tools and Emacs build/runtime deps..."
sudo apt install -y \
  git curl unzip ripgrep fd-find build-essential \
  cmake libtool-bin \
  sqlite3 libsqlite3-dev \
  libxml2-utils shfmt sbcl shellcheck markdown \
  libgccjit-13-dev libgtk-3-dev libgnutls28-dev \
  emacs

# Doom expects `fd`; Debian/Ubuntu ship it as `fdfind`.
echo "-> Linking fd -> fdfind..."
mkdir -p "$HOME/.local/bin"
if command -v fdfind >/dev/null 2>&1; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

# Fonts (Nerd Font symbols; config.el uses "Symbols Nerd Font Mono")
echo "-> Installing fonts..."
sudo apt install -y fonts-noto-color-emoji
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
FONT_TMP="$(mktemp -d)"
if curl -fL -o "$FONT_TMP/symbols.zip" \
  "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.zip"; then
  unzip -o "$FONT_TMP/symbols.zip" -d "$FONT_TMP/symbols" >/dev/null
  cp "$FONT_TMP"/symbols/*.ttf "$FONT_DIR"/ 2>/dev/null || true
  fc-cache -f "$FONT_DIR" >/dev/null
else
  echo "   (warning) Nerd Font download failed; run 'M-x nerd-icons-install-fonts' in Emacs later."
fi
rm -rf "$FONT_TMP"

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

# Shell env
for rcfile in ~/.bashrc ~/.zshrc; do
  if [ -f "$rcfile" ]; then
    if ! grep -q '.config/emacs/bin' "$rcfile"; then
      {
        echo ''
        echo '# Doom Emacs'
        echo 'export PATH="$HOME/.local/bin:$HOME/.config/emacs/bin:$PATH"'
        echo 'export DOOMDIR="$HOME/.config/doom"'
      } >> "$rcfile"
    fi
  fi
done

# Install packages for our config, then snapshot env for GUI Emacs.
# (Config is already symlinked, so 'doom sync' is the right entry point.)
echo "-> Running doom sync (installs packages; first run takes a while)..."
"$DOOM_DIR/bin/doom" sync
"$DOOM_DIR/bin/doom" env

cat <<'EOF'

==> Base installation complete on WSL2.

Next steps:
  1. Open a new shell (or 'source ~/.bashrc') so PATH/DOOMDIR are set.
  2. Launch Emacs:  emacs   (or  emacs -nw)
  3. Run  M-x doom/doctor  to check health.

IMPORTANT - language tooling is NOT installed yet:
  * Your JS/TS/JSON/YAML stack needs Node (see DEPENDENCIES.md, section 0).
  * After installing any tool, run 'doom env' so GUI Emacs can find it.
  * See DEPENDENCIES.md for per-language servers/formatters.
EOF
