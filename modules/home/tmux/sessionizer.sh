# tmux-sessionizer [DIR]
#
# One tmux session per project. Switches to the session for DIR, creating it
# there if needed, or attaches when run outside tmux. Without DIR, pick in fzf
# from the running sessions (most recently used first), then the git checkouts
# under $HOME, worktrees included. Bound to prefix f; `t` in the shell.
#
# In the picker: Enter opens, Ctrl-x kills the highlighted session.
#
# fzf_colors is set by modules/home/tmux/default.nix.

# Directories under $HOME not worth searching for checkouts. Checkouts inside
# any hidden directory (~/.claude/plugins/...) are skipped too.
excludes=(
  node_modules .cache .local .npm .bun .cargo .rustup go .nix-defexpr
  .vscode-server .cursor-server .direnv target dist
)

list() {
  { tmux list-sessions -F '#{session_last_attached} #{session_name}' 2>/dev/null || true; } |
    sort -rn | cut -d' ' -f2- |
    while IFS= read -r name; do
      printf 'S\t%s\t● %s\n' "$name" "$name"
    done

  local args=(--hidden --no-ignore --prune --max-depth 5 --glob .git)
  local dir
  for dir in "${excludes[@]}"; do
    args+=(--exclude "$dir")
  done
  fd "${args[@]}" "$HOME" 2>/dev/null |
    sed -E 's#/\.git/?$##' | { grep -Ev "^$HOME/(.*/)?\." || true; } | sort -u |
    while IFS= read -r dir; do
      printf 'D\t%s\t  %s\n' "$dir" "${dir/#$HOME/\~}"
    done
}

preview() {
  case $1 in
    S) tmux capture-pane -ep -t "=$2:" 2>/dev/null ;;
    D)
      git -C "$2" -c color.ui=always log --oneline --decorate -n 20 2>/dev/null
      echo
      git -C "$2" -c color.ui=always status --short 2>/dev/null | head -n 40
      ;;
  esac
}

# A session name for DIR: its basename, or parent-basename when another
# directory already has that name. tmux doesn't allow "." or ":" in names.
session_for() {
  local dir=$1 name
  name=$(basename "$dir")
  name=${name//[.:]/_}
  if tmux has-session -t "=$name" 2>/dev/null &&
    [[ $(tmux display-message -p -t "=$name:" '#{session_path}') != "$dir" ]]; then
    name=$(basename "$(dirname "$dir")")-$name
    name=${name//[.:]/_}
  fi
  echo "$name"
}

open() {
  local name=$1
  if [[ -n ${TMUX:-} ]]; then
    tmux switch-client -t "=$name"
  else
    exec tmux attach-session -t "=$name"
  fi
}

open_dir() {
  local dir name
  dir=$(realpath -- "$1")
  name=$(session_for "$dir")
  tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$dir"
  open "$name"
}

case ${1:-} in
  --list)
    list
    exit
    ;;
  --preview)
    preview "$2" "$3"
    exit
    ;;
  --kill)
    if [[ $2 == S ]]; then
      tmux kill-session -t "=$3"
    fi
    exit
    ;;
  -h | --help)
    echo "usage: tmux-sessionizer [DIR]   (no DIR: pick a session or project with fzf)"
    exit
    ;;
  ?*)
    open_dir "$1"
    exit
    ;;
esac

self=$(realpath -- "$0")
line=$(
  list | fzf \
    --delimiter='\t' --with-nth=3 --no-sort --layout=reverse --info=inline-right \
    --prompt='  ' --pointer='▌' --marker='▌' \
    --header='enter: open · ctrl-x: kill session' --header-first \
    --preview="'$self' --preview {1} {2}" --preview-window='right,55%,border-left' \
    --bind="ctrl-x:execute-silent('$self' --kill {1} {2})+reload('$self' --list)" \
    --color="$fzf_colors"
) || exit 0

kind=${line%%$'\t'*}
rest=${line#*$'\t'}
target=${rest%%$'\t'*}

if [[ $kind == S ]]; then
  open "$target"
else
  open_dir "$target"
fi
