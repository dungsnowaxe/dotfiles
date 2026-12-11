# Migration audit and validation

## Audit and decisions

- The legacy Mac and devbox installers had overlapping symlink lists. On the
  audited Mac, 20 config and guidance links pointed into the legacy checkout;
  two shared skill links did too. Five other owned skill names already had
  local entries. The replacement is staged separately to keep those links
  alive, and skill adoption opts in only to replacing known links.
- Shell, Git, tmux, Starship, Pi launchers and keybindings, and agent guidance
  belong to dotfiles. Browsify, Karabiner and the existing Herdr trial remain
  Mac-only. Ghostty config was local, Finicky was already undeployed, and the
  tracked Zsh backup was removed from the new tree without rewriting history.
- Reusable skills and supporting files alone were split into the skills repo.
  A separate Git clone and per-skill links allow independent updates without a
  submodule pin or a permanent copy in dotfiles. Third-party installs remain
  opt-in; app state and global installer locks remain local.

## Passed

- `sh tests/migration.sh` on Apple Silicon macOS with chezmoi 2.75.0: preview did not replace the seeded legacy link; apply replaced it in a disposable home; verify passed; second apply produced an empty diff. Local Git identity, Zsh startup/worktree function, managed agent guidance, and actual tmux config loading were checked.
- The same smoke test checked skill clone, preservation of unrelated links and local directories, explicit legacy adoption, fast-forward propagation, pruning a removed skill's link, and unlinking without deleting the checkout. It used a temporary, local Git upstream. A separate disposable install fetched the seven actual skills from GitHub.
- OpenCode 2.5.1 and Codex 0.176.0 listed all seven skills from the disposable home via their local skill-list APIs. Pi 1.9.1 listed all seven as inherited global resources. Claude Code 2.1.341 debug output reported seven loaded personal skills. No provider authentication was used.
- `sh -n`, `zsh -n`, `bash -n`, `node --check`, and `git diff --check` passed on the migration. The extracted skills tree matches the original; the three skills-changing commits were preserved by the split. A filename-only check for common credential patterns found no candidates in the extracted snapshots. This is not a comprehensive secret scan.

## Existing failures

- `python3 tests/pi-worktree.py`: 7 of 9 passed on macOS/Node 26.15.0, both before and after migration. Two interactive resume tests fail with `EAGAIN` during a second PTY read. Launcher behavior and regression cases are unchanged by this migration.
- `brew bundle check --file=Brewfile --no-upgrade`: Discord, Gonhanh, Hopper Disassembler, and `ui-ux-pro-max-cli` reported missing. The same four were missing in the baseline. The check did not install packages.

- [GitHub Actions smoke test](https://github.com/dungsnowaxe/dotfiles/actions/runs/48728788482) passed on Ubuntu 24.04 and macOS 15. Separate disposable-home runs verified a fresh GitHub bootstrap and repeatable linking for non-default agent directories.

## Limits

- The personal devbox and VPS were not accessed. Authenticated skill invocation, ZCode/Qoder discovery, and macOS GUI behavior were not exercised. Ghostty and private agent settings were not imported or validated.
- The existing Mac home and legacy checkout were left in place. Review each host's actual `chezmoi diff` and follow the adoption steps before changing it.
