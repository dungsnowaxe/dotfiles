#!/bin/sh
# Exercise real chezmoi and Git against a disposable home and upstream.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if [ "${1:-}" != --isolated ]; then
  sandbox=$(mktemp -d)
  trap 'rm -rf "$sandbox"' EXIT
  trap 'exit 1' HUP INT TERM
  mkdir "$sandbox/home"
  env -i HOME="$sandbox/home" PATH="$PATH" TERM=xterm-256color GIT_CONFIG_NOSYSTEM=1 \
    sh "$0" --isolated "$sandbox"
  exit
fi
sandbox=$2

cm() {
  chezmoi --source "$repo" --destination "$HOME" --config "$sandbox/chezmoi.toml" \
    --persistent-state "$sandbox/chezmoi.boltdb" "$@"
}
touch "$sandbox/chezmoi.toml"
mkdir -p "$sandbox/legacy/agents/skills/fixture" "$HOME/.agents/skills" "$HOME/.claude/skills"
printf '# legacy shell\n' > "$sandbox/legacy/.zshrc"
ln -s "$sandbox/legacy/.zshrc" "$HOME/.zshrc"
printf '[user]\n\tname = Local Test\n' > "$HOME/.gitconfig.local"
cm diff > "$sandbox/diff"
test -s "$sandbox/diff"
test -L "$HOME/.zshrc"
cm apply
cm verify
cm apply
test -z "$(cm diff)"
test ! -L "$HOME/.zshrc"
test -x "$HOME/.local/bin/pi-worktree"
test "$(git config --global --includes --get user.name)" = 'Local Test'
cmp "$HOME/.claude/CLAUDE.md" "$HOME/.pi/agent/AGENTS.md"
case $(uname -s) in
  Darwin) test -f "$HOME/.config/karabiner/karabiner.json" ;;
  Linux) test ! -e "$HOME/.config/karabiner"; test ! -e "$HOME/.config/browsify" ;;
esac

(cd "$HOME" && PATH=/usr/bin:/bin zsh -ic 'whence pi >/dev/null && [[ ":$PATH:" == *":$HOME/.local/bin:"* ]]')
socket=dotfiles-test-$$
trap 'tmux -L "$socket" kill-server 2>/dev/null || true' EXIT
tmux -L "$socket" -f /dev/null new-session -d 'sleep 60'
tmux -L "$socket" source-file "$HOME/.tmux.conf"
test "$(tmux -L "$socket" show-options -gv prefix)" = C-a

# Verify discovery links, preservation of collisions and the update lifecycle.
upstream=$sandbox/upstream
git init -q -b main "$upstream"
git -C "$upstream" config user.email smoke@example.invalid
mkdir -p "$upstream/fixture" "$upstream/local-skill" "$HOME/.agents/skills/local-skill"
printf 'first\n' > "$upstream/fixture/SKILL.md"
printf 'upstream\n' > "$upstream/local-skill/SKILL.md"
printf 'local\n' > "$HOME/.agents/skills/local-skill/SKILL.md"
git -C "$upstream" add -- fixture local-skill
git -C "$upstream" commit -qm 'initial skills'
git config --global "url.file://$upstream.insteadOf" https://github.com/dungsnowaxe/skills.git
printf 'legacy\n' > "$sandbox/legacy/agents/skills/fixture/SKILL.md"
ln -s "$sandbox/legacy/agents/skills/fixture" "$HOME/.agents/skills/fixture"
sync=$repo/agents/sync-skills.sh
"$sync"
test "$(readlink "$HOME/.agents/skills/fixture")" = "$sandbox/legacy/agents/skills/fixture"
"$sync" --adopt-legacy "$sandbox/legacy"
cmp "$upstream/fixture/SKILL.md" "$HOME/.agents/skills/fixture/SKILL.md"
cmp "$upstream/fixture/SKILL.md" "$HOME/.claude/skills/fixture/SKILL.md"
printf 'updated\n' > "$upstream/fixture/SKILL.md"
git -C "$upstream" rm -q -- local-skill/SKILL.md
git -C "$upstream" commit -qam 'update and remove skills'
"$sync"
cmp "$upstream/fixture/SKILL.md" "$HOME/.agents/skills/fixture/SKILL.md"
test "$(head -n 1 "$HOME/.agents/skills/local-skill/SKILL.md")" = local
test ! -L "$HOME/.claude/skills/local-skill"
"$sync" --unlink
test ! -L "$HOME/.agents/skills/fixture"
test ! -L "$HOME/.claude/skills/fixture"
test -f "$HOME/.local/share/agent-skills/fixture/SKILL.md"

printf 'migration smoke test passed (%s)\n' "$(uname -s)"
