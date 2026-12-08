#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
destination=$HOME/.agents/skills
mkdir -p "$destination"

# Do not replace local skills, including customized upstream installations.
missing() {
  [ ! -e "$1" ] && [ ! -L "$1" ]
}

for skill in "$repo"/agents/skills/*; do
  [ -f "$skill/SKILL.md" ] || continue
  target=$destination/${skill##*/}
  if missing "$target"; then
    ln -s "$skill" "$target"
    printf 'skill: %s -> %s\n' "$target" "$skill"
  elif [ "$(readlink "$target" || true)" != "$skill" ]; then
    printf 'skill: kept existing %s\n' "$target"
  fi
done

# Claude Code discovers personal skills in its own directory.
shared_skill=$destination/commit-and-pr
claude_skill=$HOME/.claude/skills/commit-and-pr
if [ -f "$shared_skill/SKILL.md" ] && missing "$claude_skill"; then
  mkdir -p "$(dirname "$claude_skill")"
  ln -s "$shared_skill" "$claude_skill"
  printf 'skill: %s -> %s\n' "$claude_skill" "$shared_skill"
fi

[ "${SYNC_UPSTREAM_SKILLS:-0}" = 1 ] || exit 0
scratch=$(mktemp -d "$destination/.sync.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

while read -r name upstream revision directory; do
  case "$name" in ''|'#'*) continue ;; esac
  target=$destination/$name
  if ! missing "$target"; then
    printf 'skill: kept existing %s\n' "$target"
    continue
  fi
  checkout=$scratch/$upstream/$revision
  if [ ! -d "$checkout/.git" ]; then
    git init -q "$checkout"
    git -C "$checkout" remote add origin "https://github.com/$upstream.git"
    git -C "$checkout" sparse-checkout init --cone
    git -C "$checkout" sparse-checkout add "$directory"
    GIT_TERMINAL_PROMPT=0 git -C "$checkout" fetch -q --depth=1 --filter=blob:none origin "$revision"
    GIT_TERMINAL_PROMPT=0 git -C "$checkout" checkout -q --detach FETCH_HEAD
  else
    GIT_TERMINAL_PROMPT=0 git -C "$checkout" sparse-checkout add "$directory"
  fi
  [ -f "$checkout/$directory/SKILL.md" ] || {
    printf 'error: missing %s/SKILL.md at %s@%s\n' "$directory" "$upstream" "$revision" >&2
    exit 1
  }
  if missing "$target"; then
    mv "$checkout/$directory" "$target"
    printf 'skill: installed %s from %s@%s\n' "$name" "$upstream" "$revision"
  fi
done < "$repo/agents/upstream-skills.txt"

install_catalog_skill() {
  upstream=$1
  name=$2
  missing "$destination/$name" || return 0
  DISABLE_TELEMETRY=1 npx --yes skills@1.9.0 add "$upstream" --global --agent pi --skill "$name" --yes
  [ -f "$destination/$name/SKILL.md" ] || {
    printf 'error: skills CLI did not install %s\n' "$name" >&2
    exit 1
  }
}

set --
for name in anti-ui-slop harness-engineering webapp-testing; do
  if missing "$destination/$name"; then
    set -- "$@" "$name"
  fi
done
if [ "$#" -gt 0 ]; then
  DISABLE_TELEMETRY=1 npx --yes skills@1.9.0 add github/awesome-copilot --global --agent pi --skill "$@" --yes
  for name do
    [ -f "$destination/$name/SKILL.md" ] || exit 1
  done
fi
install_catalog_skill https://github.com/morluto/rea/tree/main/.agents/skills/reverse-engineer-anything reverse-engineer-anything
