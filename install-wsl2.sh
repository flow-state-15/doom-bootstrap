#!/usr/bin/env bash
set -euo pipefail

echo "==> Doom Emacs Bootstrap - WSL2 + Ubuntu"
echo "    This sets up a WORKING EDITOR (Emacs + Doom + config + fonts + base tools)."
echo "    Per-language tooling (LSP servers, formatters, Node, etc.) is documented"
echo "    in DEPENDENCIES.md and installed by you as needed."
echo ""

echo "-> Updating system..."
sudo apt update && sudo apt upgrade -y

echo "-> Installing base tools and Emacs..."
sudo apt install -y \
  git curl unzip ripgrep fd-find build-essential \
  cmake libtool-bin \
  sqlite3 libsqlite3-dev \
  libxml2-utils shfmt sbcl shellcheck markdown \
  emacs

# Doom expects `fd`; Debian/Ubuntu ship it as `fdfind`.
echo "-> Linking fd -> fdfind..."
mkdir -p "$HOME/.local/bin"
if command -v fdfind >/dev/null 2>&1; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

# Fonts (Nerd Fonts; config.el uses "JetBrainsMono Nerd Font" for text and
# "Symbols Nerd Font Mono" for icons)
echo "-> Installing fonts (JetBrains Mono + Symbols Nerd Font)..."
sudo apt install -y fonts-noto-color-emoji
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
FONT_TMP="$(mktemp -d)"
# Download a Nerd Font release asset ($1) and install its .ttf files.
install_nerd_font() {
  if curl -fL -o "$FONT_TMP/$1" \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$1"; then
    unzip -o "$FONT_TMP/$1" -d "$FONT_TMP/${1%.zip}" >/dev/null
    cp "$FONT_TMP/${1%.zip}"/*.ttf "$FONT_DIR"/ 2>/dev/null || true
  else
    echo "   (warning) $1 download failed; run 'M-x nerd-icons-install-fonts' in Emacs later."
  fi
}
install_nerd_font "JetBrainsMono.zip"
install_nerd_font "NerdFontsSymbolsOnly.zip"
fc-cache -f "$FONT_DIR" >/dev/null
rm -rf "$FONT_TMP"

# Doom Emacs
DOOM_DIR="$HOME/.config/emacs"
PERSONAL_DOOM_DIR="$HOME/.config/doom"
REPO_DOOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/doom"

echo "-> Installing Doom Emacs..."
if [ ! -d "$DOOM_DIR" ]; then
  git clone --depth 1 --recurse-submodules \
    https://github.com/doomemacs/doomemacs "$DOOM_DIR"
fi
# Doom keeps its modules in a git submodule (sources/doom+ -> doomemacs/modules).
# Without it, NO module packages install (no evil, themes, completion, LSP...),
# which looks like a broken "white" Emacs. Run this unconditionally so a
# pre-existing or partial clone gets repaired too (it's a no-op when complete).
git -C "$DOOM_DIR" submodule update --init --recursive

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
      # Written literally into the rc file so they expand at shell startup, not now.
      # shellcheck disable=SC2016
      {
        echo ''
        echo '# Doom Emacs'
        echo 'export PATH="$HOME/.local/bin:$HOME/.config/emacs/bin:$PATH"'
        echo 'export DOOMDIR="$HOME/.config/doom"'
        # One-word launcher: starts an Emacs daemon on first use (instant frames,
        # persistent session after), then opens a GUI frame. After 'doom sync',
        # restart it with: emacsclient -e '(kill-emacs)' ; em
        echo "alias em='emacsclient -c -n -a \"\"'"
      } >> "$rcfile"
    fi
  fi
done

# Notes directories (org-roam expects ~/org/roam to exist on first launch).
echo "-> Creating notes directories (~/org, ~/org/roam)..."
mkdir -p "$HOME/org/roam"

# Install packages for our config and snapshot env for GUI Emacs in one step.
# (Config is already symlinked, so 'doom sync' is the right entry point. The
# --env flag regenerates the envvar file; the old standalone 'doom env' command
# was removed in newer Doom.)
# Pre-create the init.d dir: on bleeding-edge Doom the env writer errors out if
# this directory doesn't already exist.
mkdir -p "$DOOM_DIR/.local/etc/init.d"
echo "-> Running doom sync --env (installs packages; first run takes a while)..."
"$DOOM_DIR/bin/doom" sync --env

cat <<'EOF'

==> Base installation complete on WSL2.

Next steps:
  1. Open a new shell (or 'source ~/.bashrc') so PATH/DOOMDIR are set.
  2. Launch Emacs:  emacs   (or  emacs -nw)
  3. Run  M-x doom/doctor  to check health.

IMPORTANT - language tooling is NOT installed yet:
  * Your JS/TS/JSON/YAML stack needs Node (see DEPENDENCIES.md, section 0).
  * After installing any tool, run 'doom sync --env' so GUI Emacs can find it.
  * See DEPENDENCIES.md for per-language servers/formatters.
EOF
