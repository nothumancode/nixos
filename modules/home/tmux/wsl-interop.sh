# WSL: Windows programs (clip.exe, explorer.exe, the Windows rex CLI) run
# through the socket named in WSL_INTEROP, which belongs to the terminal session
# that started the process. The tmux server and its panes outlive that session,
# so when its socket is gone, switch to the newest live one. Each socket is
# named after the process that serves it: /run/WSL/<pid>_interop.
fix_wsl_interop() {
  [[ -n ${WSL_DISTRO_NAME:-} ]] || return 0

  local socket=${WSL_INTEROP:-} name newest=""
  name=${socket##*/}
  if [[ -S $socket && -d /proc/${name%_interop} ]]; then
    return 0
  fi

  for socket in /run/WSL/*_interop; do
    name=${socket##*/}
    [[ -S $socket && -d /proc/${name%_interop} ]] || continue
    if [[ -z $newest || $socket -nt $newest ]]; then
      newest=$socket
    fi
  done
  if [[ -n $newest ]]; then
    export WSL_INTEROP=$newest
  fi
}
