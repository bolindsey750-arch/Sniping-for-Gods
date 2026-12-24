# CLAUDE.md

Claude Code instructions for Sniping-for-Gods.

@AGENTS.md

## Shared memory

`AGENTS.md` and `docs/` are the project memory for every agent, including Claude Code. Do not keep a Claude-only project history in auto memory, local notes, or chat transcripts. The GitHub repository is the only official copy of the project.

If Claude Code auto memory disagrees with the repository docs, the repository docs win. Update the docs when a durable fact changes.

## Session workflow

- Start: follow `docs/workflows/start-session.md` or run `/start-session`
- End: follow `docs/workflows/end-session.md` or run `/end-session`
- Fetch and synchronize with the latest `origin/main` before starting and before pushing
- Work on your developer's own branch (`isaac`, `bo` or `ted`), never directly on `main`. Changes reach `main` only through a pull request the group has approved.
- Commit and push each meaningful completed change, including shared memory updates
- Never force-push or overwrite another developer's history

Project skills live in `.claude/skills/`. They call the same platform-independent workflows used by Grok Build, Cursor, and Codex.

## Claude-specific notes

- Read `CLAUDE.md` together with the imported `AGENTS.md`.
- Put personal, uncommitted preferences in `CLAUDE.local.md`. That file is gitignored.
- Do not commit Claude conversation history, local settings, or credentials.
