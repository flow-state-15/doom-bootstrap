#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# Doom Emacs Uninstaller - macOS (Apple Silicon)
#
# Reverses install-macos.sh: stops Emacs, removes Emacs Plus, Doom Emacs, the
# personal-config symlink, Doom's data/state/cache, the /Applications launcher,
# and the shell-rc lines the installer added.
#
# DELIBERATELY PRESERVED (never touched):
#   * Your notes:     ~/org  and  ~/org/roam
#   * Base CLI tools: git ripgrep fd coreutils cmake libtool sqlite libxml2
#                     shfmt sbcl shellcheck discount   (shared; left installed)
#   * Nerd fonts:     left installed (harmless, shared)
#   * This repo:      the doom/ config is a symlink; only the link is removed,
#                     the repo itself is left intact
#
# Usage:
#   ./uninstall-macos.sh            # interactive (asks before deleting)
#   ./uninstall-macos.sh --dry-run  # show what would happen; change nothing
#   ./uninstall-macos.sh -y         # skip the confirmation prompt
# ============================================================================

DRY_RUN=0
ASSUME_YES=0

usage() {
  sed -n '4,25p' "$0" | sed 's/^# \{0,1\}//; s/^#$//'
}

for arg in "$@"; do
  case "$arg" in
    --dry-run | -n) DRY_RUN=1 ;;
    -y | --yes) ASSUME_YES=1 ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Try: $0 --help" >&2
      exit 2
      ;;
  esac
done

# Run a command, or just print it in dry-run mode.
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "   [dry-run] $*"
  else
    echo "   + $*"
    "$@"
  fi
}

# Remove a path: a symlink loses only the link (never its target); a real
# file/dir is removed recursively. No-op if it doesn't exist.
remove_path() {
  local p="$1"
  if [ -L "$p" ]; then
    run rm -f "$p"
  elif [ -e "$p" ]; then
    run rm -rf "$p"
  fi
}

# Strip the installer's lines from a shell rc file (backs it up first).
strip_rc() {
  local rc="$1"
  [ -f "$rc" ] || return 0
  local pattern='(# Doom Emacs|\.config/emacs/bin|DOOMDIR|alias em=)'
  grep -qE "$pattern" "$rc" || return 0
  echo "-> Cleaning Doom entries from $rc"
  grep -nE "$pattern" "$rc" | sed 's/^/     remove: /'
  if [ "$DRY_RUN" -eq 1 ]; then return 0; fi
  cp "$rc" "$rc.doom-uninstall.bak.$(date +%Y%m%d%H%M%S)"
  grep -vE "$pattern" "$rc" > "$rc.tmp" && mv "$rc.tmp" "$rc"
}

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  [ "$DRY_RUN" -eq 1 ] && return 0
  printf "Proceed with uninstall? [y/N] "
  read -r reply
  case "$reply" in
    [yY] | [yY][eE][sS]) return 0 ;;
    *)
      echo "Aborted."
      exit 1
      ;;
  esac
}

echo "==> Doom Emacs Uninstaller - macOS"
[ "$DRY_RUN" -eq 1 ] && echo "    (dry-run: nothing will be changed)"
cat <<'EOF'

This will REMOVE:
  - Emacs Plus (brew emacs-plus@30) and the d12frosted/emacs-plus tap
  - /Applications/Emacs.app (the launcher link)
  - ~/.config/emacs        (Doom core + built packages + org-roam DB cache)
  - ~/.config/doom         (symlink to this repo; only the link is removed)
  - ~/.local/share/doom, ~/.local/state/doom, ~/.cache/doom
  - ~/.emacs.d, ~/.doom.d  (legacy locations, only if present)
  - Doom lines in ~/.zshrc (PATH/DOOMDIR/em alias)  [a backup is made]

This will PRESERVE:
  - ~/org and ~/org/roam   (your notes)
  - Base CLI tools (git, ripgrep, fd, sqlite, sbcl, shellcheck, ...)
  - Nerd fonts

EOF

confirm

echo "-> Stopping any running Emacs..."
if [ "$DRY_RUN" -eq 0 ]; then
  emacsclient -e '(kill-emacs)' 2> /dev/null || true
  pkill -f "[Ee]macs.*-daemon" 2> /dev/null || true
  pkill -f "Emacs.app/Contents/MacOS/Emacs" 2> /dev/null || true
else
  echo "   [dry-run] emacsclient -e '(kill-emacs)' ; pkill Emacs daemon"
fi

echo "-> Removing Doom Emacs directories..."
remove_path "$HOME/.config/emacs"
remove_path "$HOME/.config/doom"
remove_path "$HOME/.local/share/doom"
remove_path "$HOME/.local/state/doom"
remove_path "$HOME/.cache/doom"
remove_path "$HOME/.emacs.d"
remove_path "$HOME/.doom.d"

echo "-> Removing the /Applications launcher..."
remove_path "/Applications/Emacs.app"

echo "-> Removing Emacs Plus via Homebrew..."
if command -v brew > /dev/null 2>&1; then
  if brew list --versions emacs-plus@30 > /dev/null 2>&1; then
    run brew uninstall emacs-plus@30
  else
    echo "   (emacs-plus@30 not installed; skipping)"
  fi
  if brew tap 2> /dev/null | grep -q '^d12frosted/emacs-plus$'; then
    # Non-fatal: untap can refuse if other tap formulae remain.
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "   [dry-run] brew untap d12frosted/emacs-plus"
    else
      brew untap d12frosted/emacs-plus || echo "   (untap skipped)"
    fi
  fi
else
  echo "   (brew not found; skipping)"
fi

strip_rc "$HOME/.zshrc"

cat <<'EOF'

==> Uninstall complete (macOS).

  * Open a new shell so the removed PATH/DOOMDIR/alias are gone.
  * Your notes in ~/org are untouched.
  * To reinstall a clean slate:  ./install-macos.sh
EOF
