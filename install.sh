#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ "${1:-}" = --hooks ]; then
  cd "$repo"
  npm ci --ignore-scripts
  exec ./node_modules/.bin/lefthook install
fi

if ! command -v mise >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/mise" ]; then
  curl -fsSL https://mise.run | sh
fi

link() {
  source=$1
  target=$2
  mkdir -p "$(dirname "$target")"

  if [ -e "$target" ] && [ ! -L "$target" ]; then
    printf 'skip: %s already exists\n' "$target"
    return
  fi

  ln -sfn "$source" "$target"
  printf 'link: %s -> %s\n' "$target" "$source"
}

link "$repo/.zshrc" "$HOME/.zshrc"
link "$repo/.zprofile" "$HOME/.zprofile"
link "$repo/.tmux.conf" "$HOME/.tmux.conf"
link "$repo/.config/herdr/config.toml" "$HOME/.config/herdr/config.toml"
link "$repo/pi/keybindings.json" "$HOME/.pi/agent/keybindings.json"
link "$repo/.gitconfig" "$HOME/.gitconfig"
link "$repo/.config/browsify/config.toml" "$HOME/.config/browsify/config.toml"
link "$repo/.config/starship.toml" "$HOME/.config/starship.toml"
link "$repo/.config/git/ignore" "$HOME/.config/git/ignore"
link "$repo/bin/pi-worktree" "$HOME/.local/bin/pi-worktree"
link "$repo/bin/pi-launch" "$HOME/.local/bin/pi-launch"
link "$repo/bin/dotfiles-check" "$HOME/.local/bin/dotfiles-check"
link "$repo/.config/pi-worktree/setup.example" "$HOME/.config/pi-worktree/setup.example"
link "$repo/.config/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json"

sh "$repo/agents/install.sh"
