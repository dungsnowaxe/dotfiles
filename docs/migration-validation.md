# Migration validation

## Passed

- `sh tests/migration.sh` on Apple Silicon macOS with chezmoi 2.75.0: preview did not replace the seeded legacy link; apply replaced it in a disposable home; verify passed; second apply produced an empty diff. Local Git identity, Zsh startup/worktree function, managed agent guidance, and actual tmux config loading were checked.
- The same smoke test checked skill clone, preservation of unrelated links and local directories, explicit legacy adoption, fast-forward propagation, pruning a removed skill's link, and unlinking without deleting the checkout. It used a temporary, local Git upstream. A separate disposable install fetched the seven actual skills from GitHub.
- OpenCode 2.5.1 and Codex 0.176.0 listed all seven skills from the disposable home via their local skill-list APIs. Pi 1.9.1 reported linked skills as inherited global resources in its resource UI. No provider authentication was used.
- `sh -n`, `zsh -n`, `bash -n`, `node --check`, and `git diff --check` passed on the migration. The extracted skills tree matches the original; the three skills-changing commits were preserved by the split. A filename-only check for common credential patterns found no candidates in the extracted snapshots. This is not a comprehensive secret scan.

## Existing failures

- `python3 tests/pi-worktree.py`: 7 of 9 passed on macOS/Node 26.15.0, both before and after migration. Two interactive resume tests fail with `EAGAIN` during a second PTY read. Launcher behavior and regression cases are unchanged by this migration.
- `brew bundle check --file=Brewfile --no-upgrade`: Discord, Gonhanh, Hopper Disassembler, and `ui-ux-pro-max-cli` reported missing. The same four were missing in the baseline. The check did not install packages.

## Limits

- The [smoke-test workflow](https://github.com/dungsnowaxe/dotfiles/actions/workflows/migration.yml) runs on Ubuntu 24.04 and macOS. Linux target rendering was also checked locally by overriding chezmoi's OS data. This does not validate the personal devbox or VPS; neither has been changed.
- Claude Code personal skill symlink support was checked against its official documentation; live authenticated skill invocation, ZCode/Qoder discovery, and macOS GUI behavior were not exercised. Ghostty and private agent settings were not imported or validated.
- The existing Mac home and legacy checkout were left in place. Review each host's actual `chezmoi diff` and follow the adoption steps before changing it.
