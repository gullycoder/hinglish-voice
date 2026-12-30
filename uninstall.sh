#!/bin/bash
# Removes the hinglish command, its models and your word list.
set -euo pipefail
printf 'Delete ~/.hinglish, including your word list? [y/N] '
read -r a
case "$a" in y|Y) ;; *) echo "Nothing removed."; exit 0 ;; esac
rm -rf "$HOME/.hinglish"
RC="$HOME/.zshrc"
if [ -f "$RC" ]; then
  tmp=$(mktemp)
  grep -vF 'export PATH="$HOME/.hinglish/bin:$PATH"' "$RC" > "$tmp" || true
  cat "$tmp" > "$RC"
  rm -f "$tmp"
fi
echo "Removed. ffmpeg and Rust were left installed."
