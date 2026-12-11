#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

link_override() {
  [ "$1" != "$2" ] || return 0
  target=$1/$3
  source=$4
  [ -f "$source" ] || { printf 'apply the managed files first: %s\n' "$source" >&2; return 1; }
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    return 0
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'kept existing %s; back it up before linking\n' "$target" >&2
    return 1
  fi
  mkdir -p "$1"
  ln -s "$source" "$target"
}

case "${1:-}" in
  '') action=diff ;;
  --agent-overrides)
    guide=$HOME/.config/agent-instructions/AGENTS.md
    pi_dir=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
    failed=0
    link_override "$pi_dir" "$HOME/.pi/agent" AGENTS.md "$guide" || failed=1
    link_override "$pi_dir" "$HOME/.pi/agent" keybindings.json "$HOME/.pi/agent/keybindings.json" || failed=1
    link_override "${CODEX_HOME:-$HOME/.codex}" "$HOME/.codex" AGENTS.md "$guide" || failed=1
    link_override "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" "$HOME/.claude" CLAUDE.md "$guide" || failed=1
    link_override "${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}" \
      "$HOME/.config/opencode" AGENTS.md "$guide" || failed=1
    exit "$failed"
    ;;
  --apply) shift; set -- --less-interactive "$@"; action=apply ;;
  --hooks)
    cd "$repo"
    npm ci --ignore-scripts
    exec ./node_modules/.bin/lefthook install
    ;;
  *) printf 'usage: ./install.sh [--apply [target ...] | --agent-overrides | --hooks]
' >&2; exit 2 ;;
esac

command -v chezmoi >/dev/null 2>&1 || {
  printf 'Install chezmoi first (see README.md).
' >&2
  exit 1
}
exec chezmoi --source "$repo" "$action" "$@"
