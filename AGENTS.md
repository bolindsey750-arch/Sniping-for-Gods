# AGENTS.md

Universal instructions for every AI coding agent working in this repository, including Grok Build, Claude Code, Cursor, and Codex.

This file is the shared source of truth for agent behavior. Platform-specific files (`CLAUDE.md`, Cursor rules, skills, and commands) must point here and to `docs/`. Do not maintain a separate, incompatible knowledge base in any agent, chat, or local memory store.

## Project snapshot

- **Name:** Sniping for Gods (repository: Sniping-for-Gods)
- **What it is:** A Roblox incremental collection game. Players capture mythology gods with sniper rifles and display them in a personal base.
- **Stack:** Luau, built with Rojo, tested with Lune. No uploaded assets and no secrets needed.
- **State:** Complete first version. Automated tests pass. Only partly playtested in Roblox Studio, and not published. See `docs/PROGRESS.md`.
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
| `docs/TESTING.md` | Automated tests, previews, and the Studio playtest checklist |
| `docs/CONTENT_GUIDE.md` | How to add gods, rifles, zones, events, and windows |
| `docs/SETUP_GUIDE.md` | Roblox Studio and publishing steps |
| `docs/handoffs/` | Per-session summaries |
| `docs/workflows/start-session.md` | Session start procedure |
| `docs/workflows/end-session.md` | Session end procedure |

If a fact is not in the repo, Git history, or the current user request, treat it as unknown. Do not invent product requirements, architecture, or completed work.

## GitHub is the source of truth

This repository is the only official copy of the project. Every developer and every agent works in a local clone of it.

- Do not develop in the original standalone project folder, a Studio-only place file, or any other independent copy.
- Never leave important changes or knowledge only on one computer or inside an AI conversation.
- The primary shared development branch is `main`.

## Before starting a coding session

Follow `docs/workflows/start-session.md`.

1. Fetch, and synchronize with the latest `origin/main`.
2. Read `AGENTS.md` and the relevant files under `docs/`.
3. Check recent Git commits, open branches, and pull requests.
4. Read the latest files in `docs/handoffs/`.
5. Identify work already done or in progress by other developers.
6. Do not duplicate existing work. Continue, review, or ask instead of restarting.

## During a session

- Authorized developers and their AI coding agents may commit and push directly to `main`.
- Feature branches and pull requests are optional. Use them when a change needs isolation or review.
- After each meaningful set of changes: update the shared memory it affects, commit, fetch and synchronize with the latest remote branch, then push right away. Do not wait for the end of a long session.
- Fetch regularly. When others have changed the same area, merge their work and preserve it.
- Run `tests/run_all.sh` before pushing. If something fails and you still need to push, say so in the commit message.
- Keep changes scoped to the current task.
- Prefer existing patterns. Record a proposed change of stack or approach in `docs/DECISIONS.md` before treating it as settled.
- Update shared memory when project facts change. Keep entries concise and current.
- Never commit credentials, API keys, tokens, `.env` files, private keys, or private AI conversation histories.
- Never write secrets into docs, handoffs, commit messages, or pull request descriptions.

## Rules specific to this game

- Edit files in `src/`. Script changes made only inside Roblox Studio are lost at the next build.
- The server decides prices, odds, luck, captures, trades, and purchases. Never trust the client for these.
- Never rename or reuse an id in `src/shared/Config`. Player saves refer to ids, so players would lose items.
- Read the matching section of `docs/ARCHITECTURE.md` before changing saving, trading, or purchases, and keep the crash-safety tests passing.
- Passing tests does not prove something works in Roblox. Say which of the two you checked. Changes to input, camera, looks, or sound need a Studio playtest.

## After completing significant work

Follow `docs/workflows/end-session.md`.

1. Write a session handoff in `docs/handoffs/` using `docs/handoffs/TEMPLATE.md`.
2. Update the relevant project docs (`PROGRESS.md`, and `PROJECT.md`, `ARCHITECTURE.md`, or `DECISIONS.md` when those facts changed).
3. Commit the code and the memory updates together when they belong to the same change.
4. Fetch and synchronize with the latest remote branch, then push. Open or update a pull request only when using an optional feature branch.

A session handoff must include: summary of changes, decisions, modified files, testing results, unresolved issues, and recommended next steps.

## Git collaboration

- Default and primary shared development branch: `main`.
- Authorized developers and their agents may commit and push directly to `main`.
- Feature branches and pull requests are optional.
- Fetch and synchronize with the latest remote branch before starting work and again before every push.
- If the remote moved, merge the latest changes and preserve other developers' work. Resolve conflicts carefully.
- Never force-push, never rewrite shared history, and never overwrite another developer's commits.
- Once a branch is pushed, merge instead of rebasing when a rebase would need a force-push.
- One session writes one new handoff file. Do not edit another session's handoff except to fix a factual error.
- Avoid drive-by edits to unrelated shared docs. If two agents must update `docs/PROGRESS.md`, keep the edit small and merge both versions if Git reports a conflict.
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
- Everything is pushed to GitHub
- No secrets or private conversation logs were committed
