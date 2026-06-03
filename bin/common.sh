#!/usr/bin/env bash
# Small helper functions I might use across machines.

# Quick way to sync doom after changing config
doom-sync() {
  doom sync
}

# Open current repo in Emacs
e() {
  emacsclient -n "$@" || emacs "$@"
}

# Quick doom doctor
doom-check() {
  doom doctor
}
