# Formats one file in place for micro's autofmt plugin: micro-format FILETYPE FILE.
# Formatters come from PATH, so a project's dev shell overrides the ones micro's
# wrapper appends. TypeScript and JavaScript are formatted only with the
# project's own Biome or Prettier, because their style belongs to the project.
filetype=$1
file=$2

project_tool() {
  local dir
  dir=$(dirname "$file")
  while [[ $dir != / ]]; do
    if [[ -x $dir/node_modules/.bin/$1 ]]; then
      echo "$dir/node_modules/.bin/$1"
      return
    fi
    dir=$(dirname "$dir")
  done
  command -v "$1"
}

case $filetype in
nix) nixfmt "$file" ;;
python) ruff format --quiet "$file" ;;
shell) shfmt --write "$file" ;;
typescript | javascript | json)
  if biome=$(project_tool biome); then
    "$biome" format --write "$file"
  elif prettier=$(project_tool prettier); then
    "$prettier" --write --log-level warn "$file"
  fi
  ;;
esac
