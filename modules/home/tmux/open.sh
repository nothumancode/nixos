# tmux-open: open the URL or path on stdin (tmux-fingers: Ctrl + hint). On
# WSL that's the Windows browser or Explorer, on macOS `open`, elsewhere
# xdg-open. Relative paths
# are relative to the pane's directory; a trailing :line[:column] is dropped.

target=$(cat)
target=${target/#\~/$HOME}

if [[ $target != *://* ]]; then
  target=$(sed -E 's/(:[0-9]+){1,2}:?$//' <<<"$target")
  target=$(realpath -m -- "$target")
fi

if [[ -n ${WSL_DISTRO_NAME:-} ]]; then
  fix_wsl_interop
  if [[ $target != *://* ]]; then
    target=$(wslpath -w "$target")
  fi
  explorer=$(command -v explorer.exe || echo /mnt/c/Windows/explorer.exe)
  # explorer.exe exits with 1 even when it worked.
  "$explorer" "$target" || true
elif [[ $OSTYPE == darwin* ]]; then
  exec /usr/bin/open "$target"
elif command -v xdg-open >/dev/null; then
  exec xdg-open "$target"
else
  tmux display-message "tmux-open: no xdg-open to open $target"
fi
