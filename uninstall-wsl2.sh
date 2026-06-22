#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# Doom Emacs Uninstaller - WSL2 + Ubuntu
#
# Reverses install-wsl2.sh: stops Emacs, removes the apt Emacs packages, Doom
# Emacs, the personal-config symlink, Doom's data/state/cache, and the shell-rc
# lines the installer added.
#
# DELIBERATELY PRESERVED (never touched):
#   * Your notes:     ~/org  and  ~/org/roam
#   * Base CLI tools: git curl unzip ripgrep fd-find build-essential cmake
#                     libtool-bin sqlite3 libxml2-utils shfmt sbcl shellcheck
#                     markdown  (shared; left installed)
#   * Nerd fonts:     left installed (harmless, shared)
#   * fd -> fdfind:   ~/.local/bin/fd left intact (fd-find stays)
#   * This repo:      the doom/ config is a symlink; only the link is removed,
#                     the repo itself is left intact
#
# Usage:
#   ./uninstall-wsl2.sh            # interactive (asks before deleting)
#   ./uninstall-wsl2.sh --dry-run  # show what would happen; change nothing
#   ./uninstall-wsl2.sh -y         # skip the confirmation prompt
# ============================================================================

DRY_RUN=0
ASSUME_YES=0

usage() {
  sed -n '4,27p' "$0" | sed 's/^# \{0,1\}//; s/^#$//'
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

echo "==> Doom Emacs Uninstaller - WSL2 + Ubuntu"
[ "$DRY_RUN" -eq 1 ] && echo "    (dry-run: nothing will be changed)"
cat <<'EOF'

This will REMOVE:
  - The apt Emacs packages (emacs and its pulled-in emacs-* dependencies)
  - ~/.config/emacs        (Doom core + built packages + org-roam DB cache)
  - ~/.config/doom         (symlink to this repo; only the link is removed)
  - ~/.local/share/doom, ~/.local/state/doom, ~/.cache/doom
  - ~/.emacs.d, ~/.doom.d  (legacy locations, only if present)
  - Doom lines in ~/.bashrc and ~/.zshrc (PATH/DOOMDIR/em alias)  [backups made]

This will PRESERVE:
  - ~/org and ~/org/roam   (your notes)
  - Base CLI tools (git, ripgrep, fd-find, sqlite3, sbcl, shellcheck, ...)
  - Nerd fonts, and the ~/.local/bin/fd -> fdfind link

EOF

confirm

echo "-> Stopping any running Emacs..."
if [ "$DRY_RUN" -eq 0 ]; then
  emacsclient -e '(kill-emacs)' 2> /dev/null || true
  pkill -f "[Ee]macs.*-daemon" 2> /dev/null || true
  pkill -x emacs 2> /dev/null || true
else
  echo "   [dry-run] emacsclient -e '(kill-emacs)' ; pkill emacs daemon"
fi

echo "-> Removing Doom Emacs directories..."
remove_path "$HOME/.config/emacs"
remove_path "$HOME/.config/doom"
remove_path "$HOME/.local/share/doom"
remove_path "$HOME/.local/state/doom"
remove_path "$HOME/.cache/doom"
remove_path "$HOME/.emacs.d"
remove_path "$HOME/.doom.d"

echo "-> Removing apt Emacs packages..."
removed_any=0
for pkg in emacs emacs-gtk emacs-common emacs-bin-common emacs-el emacs-nox; do
  if dpkg -s "$pkg" > /dev/null 2>&1; then
    run sudo apt-get purge -y "$pkg"
    removed_any=1
  fi
done
if [ "$removed_any" -eq 1 ]; then
  # Clean up now-orphaned emacs dependencies (conservative: no --purge).
  run sudo apt-get autoremove -y
else
  echo "   (no apt emacs packages installed; skipping)"
fi

strip_rc "$HOME/.bashrc"
strip_rc "$HOME/.zshrc"

cat <<'EOF'

==> Uninstall complete (WSL2).

  * Open a new shell so the removed PATH/DOOMDIR/alias are gone.
  * Your notes in ~/org are untouched.
  * To reinstall a clean slate:  ./install-wsl2.sh
EOF
