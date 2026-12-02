# tmux-agent-status working|waiting|idle [--bell]
#
# Called by Claude Code's hooks and pi's tmux-agent-status extension. Records
# the agent's state on its pane as the @agent_state option, which the status
# line shows, and with --bell rings the pane's bell: tmux flags the window when
# you're looking at another one, and prefix M-n jumps to it. Does nothing
# outside tmux.

state=${1:-}
bell=${2:-}

# Claude Code passes the hook's input on stdin; read it so it isn't cut off.
[[ -t 0 ]] || cat >/dev/null

[[ -n ${TMUX_PANE:-} ]] || exit 0

case $state in
  working | waiting) tmux set-option -p -t "$TMUX_PANE" @agent_state "$state" 2>/dev/null || true ;;
  idle) tmux set-option -p -u -t "$TMUX_PANE" @agent_state 2>/dev/null || true ;;
  *)
    echo "usage: tmux-agent-status working|waiting|idle [--bell]" >&2
    exit 2
    ;;
esac

if [[ $bell == --bell ]]; then
  tty=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null || true)
  if [[ -n $tty && -w $tty ]]; then
    printf '\a' >"$tty"
  fi
fi
