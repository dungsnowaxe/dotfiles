# Global agent guidance

Personal defaults across projects; follow project instructions and harness permissions.

## Safety and scope

- Never read or expose secrets, credentials, auth stores, shell history, or `.env` values. Inspect only key names or redacted structure when needed; keep sensitive data out of external queries.
- Keep changes minimal; add dependencies, plugins, agents, or MCP servers only for a concrete need.
- Run routine read-only discovery without unnecessary confirmation. Evaluate execution options, redirects, and pipelines by their effects; never bypass permissions.

## Feature discovery

For a nontrivial feature with no clear implementation path, check the repo and existing dependencies first. If the design is still open, compare up to two relevant open-source implementations with the simplest local approach. Check license compatibility and maintenance before adopting external code. If external research is out of scope, unavailable, or yields no good fit, proceed locally and briefly say why.

## CLI operations

- Inventory tracked files with `git ls-files`; add `--cached --others --exclude-standard` when untracked files matter. Use NUL-delimited filenames for programmatic handoffs.
- Prefer `rg --color=never` for content searches: `-F` literals, `-n` lines, `-l` filenames, `-q` existence. Exit 1 means no match.
- Prefer `fd --color=never` for filename discovery.
- Default to `rg`/`fd` via shell across harnesses; not every harness wraps ripgrep. Prefer a harness's native search tools only when their description confirms ripgrep/fd backing (pi's `grep`/`find` do) or when shell pipelines don't fit. Use plain `grep`/`find` only for availability, portability, or semantics.
- Use `jq` for simple JSON operations: `-r` for text, omit it for JSON; pass shell strings with `--arg`.
- Use `eza` only when a tree helps; bound depth, disable colors/icons, and exclude generated directories. Do not install tools just to satisfy these preferences.
- Scope searches and output narrowly. Respect ignore rules; include hidden/ignored paths only deliberately, without searching secrets or private application state.

## Commits and pull requests

When creating a Git commit or opening a pull request, use the `commit-and-pr` skill in `~/.agents/skills/commit-and-pr/SKILL.md`.

## birdeye-mobile

- Argent is on for me in this repo. Before calling a UI, WebView or native change done, check it once on iOS and once on Android.
- Skip that check for docs, CI, config, and logic that tests already cover.
- Run it in one subagent on a cheaper model (Sonnet in Claude Code) where the harness supports that. It reports pass/fail and what broke, not screenshots or screen trees.
- If a device or a login is missing, say what was not checked.

<!-- context7 -->
Use the `ctx7` CLI to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service — even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, porting code between libraries, platforms, or SQL dialects, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer — your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, debugging, or reviewing code that does not depend on a library or platform API, or general programming concepts.

## Steps

1. Resolve library: `npx ctx7@latest library <name> "<what to look up>"` — use the official library name with proper punctuation (e.g., "Next.js" not "nextjs", "Customer.io" not "customerio", "Three.js" not "threejs")
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question)
3. Fetch docs: `npx ctx7@latest docs <libraryId> "<what to look up>"` — run a separate `docs` command per distinct concept if the question spans multiple topics, unless it's about how they interact
4. Answer using the fetched documentation

You MUST call `library` first to get a valid ID unless the user provides one directly in `/org/project` format. Be specific about what to look up in the library's documentation — specific and detailed queries return better results than vague single words, but keep each query to a single concept unless the question is about how concepts interact; combined multi-topic queries dilute ranking and return shallow results for each topic. Do not run more than 3 commands per question. Do not include sensitive information (API keys, passwords, credentials) in queries.

For version-specific docs, use `/org/project/version` from the `library` output (e.g., `/vercel/next.js/v16.2.9`).

If a command fails with a quota error, inform the user and suggest `npx ctx7@latest login` or setting `CONTEXT7_API_KEY` env var for higher limits. Do not silently fall back to training data.
<!-- context7 -->
