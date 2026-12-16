# Dotfiles

User configuration for macOS and headless Ubuntu. `home/` is the chezmoi
source state; packages, tests, and installers stay outside it. Shared agent
skills live in [dungsnowaxe/skills](https://github.com/dungsnowaxe/skills).

## Bootstrap

On macOS, install Homebrew and `brew install chezmoi`. The full desktop inventory
is optional: after `chezmoi init`, run `chezmoi cd` and `brew bundle --file=Brewfile`
if you want those apps as well as the CLI tools. Browsify and Pi still have their
own installation paths.

On Ubuntu, install `git`, `curl`, `zsh`, and `tmux` with apt. Install chezmoi from
its [official Linux packages](https://www.chezmoi.io/install/) and put it on
`PATH`. No Homebrew or GUI packages are required. Add optional tools as needed:
`fzf`, `fd-find`, `bat`, `zoxide`, `eza`, `delta`, Starship, and mise. Use mise or
another existing runtime installer for Node.js; the Pi launcher needs modern
Node on `PATH` (22.12+ recommended). Install the agent CLIs you actually use and
authenticate each machine separately. Do not use `sudo` to apply user dotfiles.

```sh
chezmoi init https://github.com/dungsnowaxe/dotfiles.git  # no --apply
chezmoi managed
chezmoi diff
chezmoi apply --less-interactive
exec zsh -l
```

For a separate checkout, `./install.sh` previews and `./install.sh --apply`
uses that checkout with the same conflict prompts. Pass specific targets after
`--apply` for incremental adoption. Use `./install.sh --hooks` only to install
this repo's commit hooks (Node.js 22.12+).

Set the Git identity locally before committing:

```sh
git config --file ~/.gitconfig.local user.name 'Your Name'
git config --file ~/.gitconfig.local user.email 'you@example.com'
```

Chezmoi uses `delta` for Git only if it's on `PATH` when the config is rendered.
Reapply `~/.gitconfig` after installing `delta`. Put host-only Zsh overrides in
`~/.zshrc.local`; this repo does not manage it. Keep credentials and auth stores
local. If a future managed config needs a secret, use an explicit [chezmoi
secret integration](https://www.chezmoi.io/user-guide/password-managers/) rather
than recording the value or auto-importing a whole application directory.

## Adopt an existing setup

1. Leave the existing `~/dotfiles` checkout at its old revision while any live
   symlinks still point to it. Use the separate chezmoi source checkout above.
   When testing the migration branch before it lands, initialize that branch
   rather than `main`: `chezmoi init --branch migrate/chezmoi https://github.com/dungsnowaxe/dotfiles.git`.
2. Review `chezmoi managed`, then `chezmoi diff` privately: a diff can show the
   old contents of a local file. For each conflict, preserve the original file
   or symlink in a private backup outside the repository. Back up the resolved
   contents too if the symlink target isn't in the retained legacy checkout.
   Merge intended shared changes into the source, and keep local settings in
   local override files where available. Set the local Git identity before
   replacing a config that currently supplies it.
3. Run `chezmoi apply --less-interactive` (or specify one target, such as
   `chezmoi apply --less-interactive ~/.tmux.conf`). Decline unexpected changes.
   Open a fresh login shell, check `dotfiles-check`, and restart agent sessions.
4. Run the skills adoption command below separately. Keep the legacy checkout
   until **every** file and skill link on that machine has been migrated or
   deliberately left local. If needed, restore the backed-up files or symlinks
   and use the old checkout to roll back. A clean cutover on one machine does
   not update another machine's home directory.

### Agent configuration

Pi keybindings and global guidance for Pi, Claude Code, Codex, OpenCode,
ZCode, Qoder, and Antigravity are managed in their default paths. The guidance
is authored once at `home/dot_config/agent-instructions/AGENTS.md`. Pi and Codex
can prefer an existing `AGENTS.override.md`; `dotfiles-check` reports it without
changing it.

Antigravity and `agy` include the shared guide via `~/.gemini/GEMINI.md`. The
shared guide already contains the Context7 instructions. Before applying on
another machine, review any existing `GEMINI.md` and back up local rules you
want to keep.

For non-default agent directories, make the relevant environment variables
available to the installer (`PI_CODING_AGENT_DIR`, `CODEX_HOME`,
`CLAUDE_CONFIG_DIR`, `OPENCODE_CONFIG_DIR`, or `XDG_CONFIG_HOME` for OpenCode).
After apply, run `./install.sh --agent-overrides` from the source checkout to
link the reviewed overrides. It never replaces an existing file or link. Back
up conflicts before rerunning. The managed Pi keybindings stay at their default
path as the link target. Other app settings, caches and sessions stay local.

## Skills

Run `chezmoi cd`, then:

```sh
./agents/sync-skills.sh                            # install or update
./agents/sync-skills.sh --adopt-legacy ~/dotfiles    # only on approved cutover
./agents/sync-skills.sh --unlink                    # disconnect managed links
```

The first run clones GitHub into `~/.local/share/agent-skills`, then creates
one symlink per skill in `~/.agents/skills` (Pi, Codex, OpenCode) and
`~/.claude/skills` (Claude Code; respects `CLAUDE_CONFIG_DIR`). No agent skill
root is replaced. Existing directories and unrelated or broken links are
reported and preserved. Adoption only replaces links matching the legacy
checkout path (including the old Claude `commit-and-pr` link once its shared
link is migrated). To adopt a customized copy, back it up outside the discovery
roots, review it against the canonical source, and rerun sync. OpenCode scans
both compatibility roots; don't install the same skill again in its native
root. Restart agents after updates, or use Pi `/reload`.

Sync refuses a dirty checkout, uses `git pull --ff-only`, and removes dangling
links to skills deleted from that checkout. `--unlink` leaves the checkout and
all other skills intact. Re-run sync to restore links; remove the checkout
separately only when no longer needed. Edit owned skill content in the skills
repo and publish to GitHub before syncing other machines. A forwarding link
from `~/.claude` or `~/.agents` is not a second copy.

For previously curated third-party skills, `./agents/install-upstream-skills.sh`
is opt-in. It keeps existing skills, uses the revisions in `agents/upstream-skills.txt`
for the Git sources, and needs Node/npm for the four catalog skills. Those four
use floating upstream content via `npx skills@1.9.0`; they are not reproducible
pins and the installer does not update local copies. Review upstream content
before enabling. The CLI's **global** lock state is local, not a restore
manifest. For **project** installs, commit the project's `skills-lock.json`
and restore with `npx skills@1.9.0 install --frozen-lockfile` instead.

## Daily workflow

```sh
chezmoi git -- pull --ff-only   # fetch and advance the source checkout only
chezmoi diff                   # review before applying
chezmoi apply
chezmoi verify
```

- **Add:** `chezmoi add ~/.example` after checking it has no private data. Use
  `--follow` only when intentionally adopting a symlink as a regular file.
  Never import an entire agent directory. Review the source diff before staging.
- **Edit:** `chezmoi edit ~/.example`, then `chezmoi diff` and
  `chezmoi apply ~/.example`. Check `chezmoi git -- status`, stage explicit
  source paths, and commit/push in the source checkout (`chezmoi cd`).
- **Unmanage:** `chezmoi forget ~/.example` removes it from source management
  without deleting the deployed file. To remove it across hosts intentionally,
  use a reviewed chezmoi `remove_` entry after backing up the target, then diff
  and apply per host. Removing a source file alone is not a remote delete.
- **Check:** `sh tests/migration.sh` runs with a disposable home and local Git
  fixture. See [validation results](docs/migration-validation.md).

## Existing workflows

- **Pi worktrees:** `pi -w <name>` creates a sibling worktree on `pi/<name>`.
  Keeping it on exit is the default; dirty cleanup requires explicit consent.
  `pi --session <id-or-path>` can switch to the original worktree or fork into
  the current one. Session files, Git worktrees, and setup-hook trust stay local.
  For per-project setup see `~/.config/pi-worktree/setup.example`. Run launcher
  regressions with `python3 tests/pi-worktree.py`.
- **Herdr and tmux:** Prefix **Ctrl-a**; press twice to send it to the pane.
  Herdr remains macOS-only in this setup. Reload with `herdr server reload-config`;
  in tmux use **Ctrl-a r**. Newer tmux options are version-gated. For SSH from
  Ghostty, ensure the remote has its terminfo (or use a compatible terminal type).
- **Browsify:** On macOS, Ardia remains the default, with matched work domains
  routed to Zen's work workspace. If UI settings override TOML, use **Reset to
  defaults** in Browsify. `legacy/finicky.js` is reference only. Ghostty is in
  the Brewfile but no live Ghostty settings have been imported.
- **Package inventory:** Use `brew bundle check --file=Brewfile --no-upgrade`.
  Manual Discord and Hopper installs and npm packages under Vite+'s Node prefix
  may be reported missing. Browse `brew bundle dump --file=- --no-describe --no-go`
  and merge intended changes instead of replacing the inventory wholesale.
