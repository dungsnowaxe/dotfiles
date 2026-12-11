#!/bin/sh
set -eu

url=https://github.com/dungsnowaxe/skills.git
checkout=$HOME/.local/share/agent-skills
shared=$HOME/.agents/skills
claude=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills
legacy=
mode=sync

case "${1:-}" in
  '') ;;
  --adopt-legacy)
    [ "$#" -eq 2 ] || exit 2
    legacy=$(CDPATH= cd -- "$2" && pwd)
    ;;
  --unlink) [ "$#" -eq 1 ] || exit 2; mode=unlink ;;
  *) printf 'usage: %s [--adopt-legacy OLD_DOTFILES | --unlink]\n' "$0" >&2; exit 2 ;;
esac

owned_links() {
  for target in "$1"/*; do
    [ -L "$target" ] || continue
    name=${target##*/}
    [ "$(readlink "$target")" = "$checkout/$name" ] || continue
    if [ "$mode" = unlink ] || [ ! -f "$checkout/$name/SKILL.md" ]; then
      rm "$target"
      printf 'unlinked %s\n' "$target"
    fi
  done
}

if [ "$mode" = unlink ]; then
  owned_links "$shared"
  owned_links "$claude"
  exit 0
fi

if [ -e "$checkout" ] || [ -L "$checkout" ]; then
  if [ -L "$checkout" ] || [ ! -d "$checkout/.git" ] ||
     [ "$(git -C "$checkout" config --local --get remote.origin.url)" != "$url" ]; then
    printf 'not the skills checkout: %s\n' "$checkout" >&2
    exit 1
  fi
  if [ -n "$(git -C "$checkout" status --porcelain)" ]; then
    printf 'commit or move local changes before updating %s\n' "$checkout" >&2
    exit 1
  fi
  git -C "$checkout" pull --ff-only
else
  mkdir -p "${checkout%/*}"
  git clone -- "$url" "$checkout"
fi

link_skill() {
  source=$1 target=$2 old=$3
  if [ -L "$target" ]; then
    current=$(readlink "$target")
    [ "$current" != "$source" ] || return 0
    if [ -n "$legacy" ] && [ "$current" = "$old" ]; then
      rm "$target"
      if ! ln -s "$source" "$target"; then
        ln -s "$current" "$target"
        return 1
      fi
      printf 'adopted %s\n' "$target"
      return 0
    fi
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'kept existing %s\n' "$target" >&2
  else
    ln -s "$source" "$target"
    printf 'linked %s\n' "$target"
  fi
}

mkdir -p "$shared" "$claude"
for source in "$checkout"/*; do
  [ -f "$source/SKILL.md" ] || continue
  name=${source##*/}
  link_skill "$source" "$shared/$name" "$legacy/agents/skills/$name"
  old_claude=
  if [ "$name" = commit-and-pr ] && [ "$(readlink "$shared/$name" 2>/dev/null || true)" = "$source" ]; then
    old_claude=$shared/$name
  fi
  link_skill "$source" "$claude/$name" "$old_claude"
done
owned_links "$shared"
owned_links "$claude"
