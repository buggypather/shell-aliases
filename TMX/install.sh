#!/usr/bin/env bash
# Copies aliases.sh to ~/.config/shell-aliases/ and makes Termux's bash load it.
# Safe to run again: it never adds the line twice, and keeps a backup of your old copy.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
dest="${XDG_CONFIG_HOME:-$HOME/.config}/shell-aliases"
mkdir -p "$dest"
[ -f "$dest/aliases.sh" ] && cp "$dest/aliases.sh" "$dest/aliases.sh.bak"
cp "$here/aliases.sh" "$dest/aliases.sh"
line="[ -f \"$dest/aliases.sh\" ] && source \"$dest/aliases.sh\"  # shell-aliases"
added=""
for rc in "$HOME/.bashrc"; do
  [ "$rc" = "$HOME/.bashrc" ] || [ -f "$rc" ] || continue
  if ! grep -qs "# shell-aliases" "$rc"; then
    printf '\n%s\n' "$line" >> "$rc"
    added="$added $rc"
  fi
done
echo "Installed to $dest/aliases.sh"
[ -n "$added" ] && echo "Added the load line to:$added" || echo "Already set up."
echo "Open a new terminal (or run: source $dest/aliases.sh), then type: aliases"
echo "For the phone shortcuts (battery, say, notify...): pkg install termux-api, and install the Termux:API app."
echo "Run  tsetup  once so ~/storage (Downloads, Pictures...) exists."
