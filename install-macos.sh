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
  shfmt sbcl shellcheck

# Markdown renderer for :lang markdown preview. Both `discount` and the
# `markdown` formula install a binary named `markdown`, which collide in
# Homebrew. Only install discount if no `markdown` binary is already present.
if command -v markdown >/dev/null 2>&1; then
  echo "-> markdown binary already present ($(command -v markdown)); skipping discount."
else
  brew install discount
fi

echo "-> Installing Emacs Plus (native-comp)..."
brew tap d12frosted/emacs-plus
# Newer Homebrew (6.x) can require third-party taps to be explicitly trusted
# before it will load their formulae. Trust this tap if the subcommand exists.
if brew help trust >/dev/null 2>&1; then
  brew trust --tap d12frosted/emacs-plus || true
fi
brew install emacs-plus@30

echo "-> Linking Emacs.app into /Applications..."
# Symlink (not a Finder alias) so it tracks future emacs-plus upgrades, then
# register with LaunchServices so 'open -a Emacs' and Spotlight resolve it.
# The old osascript Finder-alias approach was unreliable (Spotlight often
# couldn't find the app, so 'open -a Emacs' failed).
EMACS_APP="/opt/homebrew/opt/emacs-plus@30/Emacs.app"
if [ -d "$EMACS_APP" ]; then
  ln -sfn "$EMACS_APP" /Applications/Emacs.app
  LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
  [ -x "$LSREGISTER" ] && "$LSREGISTER" -f /Applications/Emacs.app || true
fi

echo "-> Installing fonts (JetBrains Mono + Symbols Nerd Font)..."
brew install --cask font-jetbrains-mono-nerd-font font-symbols-only-nerd-font || true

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

# Shell env (zsh is the macOS default)
if ! grep -q '.config/emacs/bin' ~/.zshrc 2>/dev/null; then
  # Written literally into ~/.zshrc so they expand at shell startup, not now.
  # shellcheck disable=SC2016
  {
    echo ''
    echo '# Doom Emacs'
    echo 'export PATH="$HOME/.config/emacs/bin:$PATH"'
    echo 'export DOOMDIR="$HOME/.config/doom"'
    # One-word launcher: starts an Emacs daemon on first use (instant frames,
    # persistent session after), then opens a GUI frame. After 'doom sync',
    # restart it with: emacsclient -e '(kill-emacs)' ; em
    echo "alias em='emacsclient -c -n -a \"\"'"
  } >> ~/.zshrc
fi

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

==> Base installation complete on macOS.

Next steps:
  1. Open a new shell (or 'source ~/.zshrc') so PATH/DOOMDIR are set.
  2. Launch Emacs:  open -a Emacs   (or  emacs -nw)
  3. Run  M-x doom/doctor  to check health.

IMPORTANT - language tooling is NOT installed yet:
  * Your JS/TS/JSON/YAML stack needs Node (see DEPENDENCIES.md, section 0).
  * After installing any tool, run 'doom sync --env' so GUI Emacs can find it.
  * See DEPENDENCIES.md for per-language servers/formatters.
EOF
