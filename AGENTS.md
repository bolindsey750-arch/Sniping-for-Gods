# AGENTS.md

Universal instructions for every AI coding agent working in this repository, including Grok Build, Claude Code, Cursor, and Codex.

This file is the shared source of truth for agent behavior. Platform-specific files (`CLAUDE.md`, Cursor rules, skills, and commands) must point here and to `docs/`. Do not maintain a separate, incompatible knowledge base in any agent, chat, or local memory store.

## Project snapshot

- **Name:** Sniping-for-Gods
- **State:** Repository initialized. No application code, stack, or product requirements have been defined yet.
- **Shared memory:** Git-tracked Markdown in this repo. Read it at the start of every session.

## Shared memory map

Read these files before coding:

| File | Purpose |
| --- | --- |
| `AGENTS.md` | Universal agent rules (this file) |
| `CLAUDE.md` | Claude Code adapter; imports this file |
| `docs/PROJECT.md` | Goals, requirements, planned features |
| `docs/ARCHITECTURE.md` | Architecture, dependencies, codebase structure |
| `docs/DECISIONS.md` | Technical decisions and reasoning |
| `docs/PROGRESS.md` | Completed work, current status, bugs, next tasks |
| `docs/handoffs/` | Per-session summaries |
| `docs/workflows/start-session.md` | Session start procedure |
| `docs/workflows/end-session.md` | Session end procedure |

If a fact is not in the repo, Git history, or the current user request, treat it as unknown. Do not invent product requirements, architecture, or completed work.

## Before starting a coding session

Follow `docs/workflows/start-session.md`.

1. Read `AGENTS.md` and the relevant files under `docs/`.
2. Check recent Git commits, open branches, and pull requests.
3. Read the latest files in `docs/handoffs/`.
4. Identify work already done or in progress by other developers.
5. Do not duplicate existing work. Continue, review, or ask instead of restarting.

## During a session

- Work on a feature branch. Do not commit directly to `main`.
- Keep changes scoped to the current task.
- Prefer existing patterns once code exists. Until then, record proposed stack choices in `docs/DECISIONS.md` before treating them as settled.
- Update shared memory when project facts change. Keep entries concise and current.
- Never commit credentials, API keys, tokens, `.env` files, private keys, or private AI conversation histories.
- Never write secrets into docs, handoffs, commit messages, or pull request descriptions.

## After completing significant work

Follow `docs/workflows/end-session.md`.

1. Write a session handoff in `docs/handoffs/` using `docs/handoffs/TEMPLATE.md`.
2. Update the relevant project docs (`PROGRESS.md`, and `PROJECT.md`, `ARCHITECTURE.md`, or `DECISIONS.md` when those facts changed).
3. Commit the code and the memory updates together when they belong to the same change.
4. Push the feature branch and open or update a pull request.

A session handoff must include: summary of changes, decisions, modified files, testing results, unresolved issues, and recommended next steps.

## Git collaboration

- Default branch: `main`.
- Create a feature branch for each unit of work.
- Open a pull request for review before merging to `main`.
- Pull or rebase onto the latest base branch before starting and before opening a pull request.
- One session writes one new handoff file. Do not edit another session's handoff except to fix a factual error.
- Avoid drive-by edits to unrelated shared docs. If two agents must update `docs/PROGRESS.md`, keep the edit small and rebase if Git reports a conflict.
- Resolve conflicts in shared memory by preserving both sides' facts, then rewriting the file so it is accurate and concise.

## Native agent integrations

Use the shared workflows. Platform files only adapt those workflows:

- **All agents:** `AGENTS.md` and `docs/`
- **Claude Code:** `CLAUDE.md`, `.claude/skills/`
- **Codex:** `AGENTS.md`, `.agents/skills/`
- **Cursor:** `AGENTS.md`, `.cursor/rules/`, `.cursor/skills/`, `.cursor/commands/`
- **Grok Build:** `AGENTS.md`, `.grok/rules/`, `.grok/skills/`, `.grok/commands/`, and `.agents/skills/`

Canonical session procedures live in `docs/workflows/`. Skills and commands must follow those files.

## What "done" means

Work is not complete until:

- The requested change is implemented or the blocker is documented
- Relevant tests or checks were run, or the handoff explains why they could not be run
- Shared memory matches the repository state
- A handoff exists for significant work
- No secrets or private conversation logs were committed
