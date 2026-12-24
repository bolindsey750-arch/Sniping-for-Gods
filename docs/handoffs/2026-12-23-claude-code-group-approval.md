# Session handoff

- **Date:** 2026-12-23
- **Agent:** Claude Code
- **Branch:** `docs/group-approval`
- **Author / developer:** `isaaccoogan96-byte`

## Summary of changes

Created the personal branches `isaac`, `bo` and `ted` from `main`, and changed the shared rules so that nothing reaches `main` until the group approves it. No game code changed.

## Decisions

- Personal branches and group approval. It replaces "Direct collaboration on `main`" in `docs/DECISIONS.md`.

## Modified files

- `AGENTS.md` (new "Branches and approval" section), `CLAUDE.md`, `README.md`
- `docs/DECISIONS.md`, `docs/PROGRESS.md`, `docs/workflows/`
- Rules, skills and commands in `.agents/`, `.claude/`, `.cursor/` and `.grok/`
- `.github/pull_request_template.md`

## Testing results

- `tests/run_all.sh` passes. Only documentation changed, so nothing was checked in Roblox Studio.

## Unresolved issues

- GitHub does not enforce the rule yet. The repository owner has to protect `main` in the repository settings.
- Ted needs write access before he can push to `ted` or have his approval counted.

## Recommended next steps

1. Protect `main`: require a pull request and 2 approvals.
2. Give Ted write access.
3. Everyone switches to their own branch and merges the latest `main` into it.

## Shared memory updates

See "Modified files".
