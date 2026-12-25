# AGENTS.md

Universal instructions for every AI coding agent working in this repository, including Grok Build, Claude Code, Cursor, and Codex.

This file is the shared source of truth for agent behavior. Platform-specific files (`CLAUDE.md`, Cursor rules, skills, and commands) must point here and to `docs/`. Do not maintain a separate, incompatible knowledge base in any agent, chat, or local memory store.

## Project snapshot

- **Name:** Sniping for Gods (repository: Sniping-for-Gods)
- **What it is:** A Roblox RNG sniping and collecting game. Mythology gods walk across a long hall, the Passage. Players shoot them from a balcony, every hit rolls luck, size and variant with true odds, and the gods earn Glory in a personal temple.
- **Stack:** Luau, built with Rojo, tested with Lune. No uploaded assets and no secrets needed.
- **State:** Rebuilt from scratch on 2026-12-23. Automated tests pass, checked in Roblox Studio by one player, not published. The earlier island game lives only in Git history: see `docs/ARCHIVE.md`. See `docs/PROGRESS.md`.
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
| `docs/TESTING.md` | Automated tests and the Studio playtest checklist |
| `docs/CONTENT_GUIDE.md` | How to add gods, rifles, zones, and windows |
| `docs/ARCHIVE.md` | Where the old island game and its features are in Git history |
| `docs/SETUP_GUIDE.md` | Roblox Studio and publishing steps |
| `docs/handoffs/` | Per-session summaries |
| `docs/workflows/start-session.md` | Session start procedure |
| `docs/workflows/end-session.md` | Session end procedure |

If a fact is not in the repo, Git history, or the current user request, treat it as unknown. Do not invent product requirements, architecture, or completed work.

## GitHub is the source of truth

This repository is the only official copy of the project. Every developer and every agent works in a local clone of it.

- Do not develop in the original standalone project folder, a Studio-only place file, or any other independent copy.
- Never leave important changes or knowledge only on one computer or inside an AI conversation.
- `main` holds only what the group has approved. Each developer works on their own branch. See "Branches and approval".

## Before starting a coding session

Follow `docs/workflows/start-session.md`.

1. Fetch, and synchronize with the latest `origin/main`.
2. Read `AGENTS.md` and the relevant files under `docs/`.
3. Check recent Git commits, open branches, and pull requests.
4. Read the latest files in `docs/handoffs/`.
5. Identify work already done or in progress by other developers.
6. Do not duplicate existing work. Continue, review, or ask instead of restarting.

## During a session

- Work on the branch of the developer you are helping: `finn`, `bo` or `ted`. If you do not know which developer that is, ask. Never commit or push to `main`.
- After each meaningful set of changes: update the shared memory it affects, commit, fetch and synchronize with the latest remote branch, then push to that developer's branch right away. Do not wait for the end of a long session.
- Fetch regularly. When others have changed the same area, merge their work and preserve it.
- Run `tests/run_all.sh` before pushing. If something fails and you still need to push, say so in the commit message.
- Keep changes scoped to the current task.
- Prefer existing patterns. Record a proposed change of stack or approach in `docs/DECISIONS.md` before treating it as settled.
- Update shared memory when project facts change. Keep entries concise and current.
- Never commit credentials, API keys, tokens, `.env` files, private keys, or private AI conversation histories.
- Never write secrets into docs, handoffs, commit messages, or pull request descriptions.

## Rules specific to this game

- Edit files in `src/`. Script changes made only inside Roblox Studio are lost at the next build.
- The server decides spawns, prices, odds, luck, catches, rewards, inventory and Glory. Never trust the client for these.
- Never delete a god model. All 117 live in `src/shared/GodModels`, one file each, and are listed in `src/shared/GodRegistry.luau`.
- Odds shown to players must be the odds the server rolls with. Both come from `src/shared/Odds.luau` and `GodRegistry`. Never write a chance by hand.
- Never rename or reuse the id of a god, rifle or zone. Player saves refer to ids, so players would lose items. Sizes and variants are saved by position, so add new ones only at the end.
- Read the matching section of `docs/ARCHITECTURE.md` before changing saving, and keep the saving tests passing.
- Passing tests does not prove something works in Roblox. Say which of the two you checked. Changes to input, camera, looks, or sound need a Studio playtest.

## After completing significant work

Follow `docs/workflows/end-session.md`.

1. Write a session handoff in `docs/handoffs/` using `docs/handoffs/TEMPLATE.md`.
2. Update the relevant project docs (`PROGRESS.md`, and `PROJECT.md`, `ARCHITECTURE.md`, or `DECISIONS.md` when those facts changed).
3. Commit the code and the memory updates together when they belong to the same change.
4. Fetch and synchronize with the latest remote branch, then push. When the work is ready for the group, open or update a pull request to `main`.

A session handoff must include: summary of changes, decisions, modified files, testing results, unresolved issues, and recommended next steps.

## Branches and approval

| Branch | Who works on it |
| --- | --- |
| `main` | Nobody directly. The approved version of the game |
| `finn` | Finn and their agents |
| `bo` | Bo and their agents |
| `ted` | Ted and their agents |

1. Before starting, merge the latest `origin/main` into your branch.
2. Commit and push to your branch as often as you like. The approved game does not change.
3. When something is ready, open a pull request from your branch to `main`. Say what changed, how it was tested, and what was not tested.
4. **Both other developers approve it on GitHub.** An AI agent must not approve a pull request, and must not merge one until both approvals are there and its developer asks for the merge.
5. Merge with **Create a merge commit**. Do not squash or rebase, and do not delete the branch, because personal branches are reused.
6. After any merge, everyone brings the new `main` into their own branch.

A pull request contains everything on its branch that is not in `main` yet, including later pushes. Finish and merge one topic before starting the next. To work on two things at once, create a separate branch such as `feature/sandstorm`.

Do not push to another developer's branch unless they ask.

## Git collaboration

- Default branch: `main`. It changes only through approved pull requests.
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
