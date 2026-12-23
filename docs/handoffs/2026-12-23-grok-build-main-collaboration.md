# Session handoff

- **Date:** 2026-12-23
- **Agent:** Grok Build
- **Branch:** `main`
- **Author / developer:** bolindsey750-arch

## Summary of changes

Updated the existing collaborative AI development framework so authorized developers and their AI coding agents can commit and push directly to `main`. `main` is now the primary shared development branch. Feature branches and pull requests remain available, but they are optional.

The shared memory architecture was preserved. No application features were added or changed. Other developers' imported game code, docs, and the earlier project-import handoff were left intact.

Before editing, local `main` was fast-forwarded from `023fae3` to `e8bd5f0` so this work started from the merged project import.

## Decisions

- Direct collaboration on `main` replaces the earlier rule that required feature branches and pull requests.
- A separate `dev` integration branch is not required. The earlier open question about adding `dev` is closed.
- Agents must fetch and synchronize before starting work and before every push.
- Meaningful completed changes are committed and pushed automatically.
- Merge conflicts must preserve other developers' work. Force-push and history rewrites are forbidden.

These decisions are recorded in `docs/DECISIONS.md`.

## Modified files

- `AGENTS.md`
- `CLAUDE.md`
- `README.md`
- `docs/DECISIONS.md`
- `docs/PROGRESS.md`
- `docs/PROJECT.md`
- `docs/ARCHITECTURE.md`
- `docs/workflows/start-session.md`
- `docs/workflows/end-session.md`
- `docs/handoffs/2026-12-23-grok-build-main-collaboration.md`
- `.github/pull_request_template.md`
- `.agents/skills/start-session/SKILL.md`
- `.agents/skills/end-session/SKILL.md`
- `.claude/skills/start-session/SKILL.md`
- `.claude/skills/end-session/SKILL.md`
- `.cursor/rules/shared-memory.mdc`
- `.cursor/skills/start-session/SKILL.md`
- `.cursor/skills/end-session/SKILL.md`
- `.cursor/commands/start-session.md`
- `.cursor/commands/end-session.md`
- `.grok/rules/shared-memory.md`
- `.grok/skills/start-session/SKILL.md`
- `.grok/skills/end-session/SKILL.md`
- `.grok/commands/start-session.md`
- `.grok/commands/end-session.md`

## Testing results

- Confirmed local `main` matched `origin/main` after the project import.
- Reviewed Cursor, Claude Code, Grok Build, and Codex adapters so they point at the updated shared workflows and no longer forbid direct commits to `main`.
- `tests/run_all.sh` could not be run: `lune` and `rokit` are not installed on this machine. Game source was not changed.

## Unresolved issues

- Game playtest, Studio checks, and publishing work listed in `docs/PROGRESS.md` are unchanged.
- Automated tests were not re-run in this session because the Luau test tools are not installed here.

## Recommended next steps

1. Continue from the priorities in `docs/PROGRESS.md`.
2. Keep fetching and synchronizing with `origin/main` before starting and before pushing.
3. Install Rokit and run `tests/run_all.sh` on the next game-code change.

## Shared memory updates

Updated `AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/DECISIONS.md`, `docs/PROGRESS.md`, session workflows, and the native adapters for every supported agent.
