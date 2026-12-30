#!/bin/bash
# Installs the `hinglish` command: Hinglish speech to text in the terminal, on this computer.
# Uses TinyASR (github.com/dkaraush/tinyasr, Apache 2.0). Everything goes in ~/.hinglish;
# remove it with ./uninstall.sh
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="$HOME/.hinglish"
COMMIT=c2e03f26442ab2e4b9e14c3919a85eede2f86d84
RAW="https://raw.githubusercontent.com/dkaraush/tinyasr/$COMMIT/models"

say() { printf '\n%s\n' "$*"; }

# 1. Tools
missing=""
command -v ffmpeg >/dev/null || missing="$missing ffmpeg"
command -v cargo >/dev/null || missing="$missing rust"
if [ -n "$missing" ]; then
  command -v brew >/dev/null || { say "Please install Homebrew first (https://brew.sh), then run this again."; exit 1; }
  say "Installing with Homebrew:$missing"
  # shellcheck disable=SC2086
  brew install $missing
fi
command -v git >/dev/null || { say "Please run 'xcode-select --install' first, then run this again."; exit 1; }

mkdir -p "$HOME_DIR/bin" "$HOME_DIR/models" "$HOME_DIR/app/src"

# 2. Speech engine: source code only, at one fixed version
if [ "$(git -C "$HOME_DIR/tinyasr" rev-parse HEAD 2>/dev/null || true)" != "$COMMIT" ]; then
  say "Downloading the speech engine..."
  rm -rf "$HOME_DIR/tinyasr"
  git init -q "$HOME_DIR/tinyasr"
  cd "$HOME_DIR/tinyasr"
  git remote add origin https://github.com/dkaraush/tinyasr.git
  git config remote.origin.promisor true
  git config remote.origin.partialclonefilter blob:none
  git sparse-checkout set src include
  git fetch -q --depth 1 --filter=blob:none origin "$COMMIT"
  git -c advice.detachedHead=false checkout -q "$COMMIT"
fi

# 3. Hindi model, checked against known fingerprints
get_model() { # name sha256
  [ -f "$HOME_DIR/models/$1" ] && return 0
  curl -fL --progress-bar "$RAW/$1.gz" -o "$HOME_DIR/models/$1.gz"
  got=$( (shasum -a 256 "$HOME_DIR/models/$1.gz" 2>/dev/null || sha256sum "$HOME_DIR/models/$1.gz") | cut -d' ' -f1)
  [ "$got" = "$2" ] || { rm -f "$HOME_DIR/models/$1.gz"; say "The download of $1 was damaged. Please run this again."; exit 1; }
  gunzip -f "$HOME_DIR/models/$1.gz"
}
say "Downloading the Hindi model (about 34 MB)..."
get_model hi-mr-ur.tzf 5f537351717b1770462a9d5b5c073e02a8f861b7610afcf517f7b7127cff3840
get_model silero_vad.onnx 4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13

# 4. Small program that turns sound into text
cp "$HERE/app/Cargo.toml" "$HOME_DIR/app/"
cp "$HERE/app/src/main.rs" "$HOME_DIR/app/src/"
say "Building (about a minute)..."
cd "$HOME_DIR/app"
cargo build --release --quiet
cp target/release/hinglish-asr "$HOME_DIR/bin/"

# 5. Your own words: names and technical terms the model should expect
[ -f "$HOME_DIR/words.txt" ] || cp "$HERE/words.example.txt" "$HOME_DIR/words.txt"

# 6. The command
cp "$HERE/bin/hinglish" "$HOME_DIR/bin/hinglish"
chmod +x "$HOME_DIR/bin/hinglish"

# 7. Make the command available in new terminal windows
LINE='export PATH="$HOME/.hinglish/bin:$PATH"'
RC="$HOME/.zshrc"
grep -qsF "$LINE" "$RC" || printf '\n%s\n' "$LINE" >> "$RC"

say "Done. Open a new terminal window and type: hinglish"
