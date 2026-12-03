# tmux-clipboard-copy: copy stdin to the system clipboard. tmux runs it for
# copy-mode yanks (copy-command) and tmux-fingers for hints.
#
# tmux also sends every copy to the terminal as OSC 52 (set-clipboard), which
# covers SSH and terminals that allow it. This covers the rest: Windows from
# WSL, macOS, then Wayland, then X11.

if [[ -n ${WSL_DISTRO_NAME:-} ]]; then
  fix_wsl_interop
  text=$(
    cat
    printf x
  )
  text=${text%x}
  # clip.exe guesses the encoding of its input. It's right about ASCII, but
  # garbles text with no ASCII in it, and keeps a byte-order mark as part of
  # the text. So anything else goes through PowerShell: about half a second
  # (tmux doesn't wait), but exact. Neovim's config/clipboard.lua does the same.
  if [[ $text == *[![:ascii:]]* ]]; then
    powershell=$(command -v powershell.exe || echo /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe)
    # shellcheck disable=SC2016 # PowerShell's $false
    printf '%s' "$text" | "$powershell" -NoLogo -NoProfile -NonInteractive -Command \
      '[Console]::InputEncoding = [Text.UTF8Encoding]::new($false); Set-Clipboard -Value ([Console]::In.ReadToEnd())'
  else
    printf '%s' "$text" | "$(command -v clip.exe || echo /mnt/c/Windows/System32/clip.exe)"
  fi
elif [[ $OSTYPE == darwin* ]]; then
  exec /usr/bin/pbcopy
elif [[ -n ${WAYLAND_DISPLAY:-} ]] && command -v wl-copy >/dev/null; then
  exec wl-copy
elif [[ -n ${DISPLAY:-} ]] && command -v xclip >/dev/null; then
  exec xclip -selection clipboard -in
elif [[ -n ${DISPLAY:-} ]] && command -v xsel >/dev/null; then
  exec xsel --clipboard --input
else
  cat >/dev/null
fi
