# Decisions

Record accepted technical decisions here. Include the date, the decision, and the reason. If a choice is still open, list it under Open questions.

## 2026-12-23 — Shared Git memory is the source of truth

**Decision:** Project knowledge lives in Git-tracked Markdown (`AGENTS.md`, `CLAUDE.md`, and `docs/`), not in any one agent's private memory or chat history.

**Reason:** Multiple developers will use Grok Build, Claude Code, Cursor, and Codex. A shared, platform-independent record lets any agent reconstruct current state without access to someone else's conversations.

## 2026-12-23 — AGENTS.md is the universal instruction file

**Decision:** `AGENTS.md` holds collaboration rules for every agent. `CLAUDE.md` imports `AGENTS.md` and adds only Claude Code notes. Cursor, Grok Build, and Codex adapters point back to the same files.

**Reason:** Separate instruction files drift. One universal file plus thin adapters keeps behavior aligned.

## 2026-12-23 — Session handoffs are separate files

**Decision:** Each significant session writes a new file under `docs/handoffs/` using `docs/handoffs/TEMPLATE.md`. Agents do not append every session to one shared log.

**Reason:** Separate files reduce merge conflicts when several developers finish work at the same time.

## 2026-12-23 — Feature branches and pull requests

**Decision:** Work lands on feature branches and merges to `main` through pull requests. Direct commits to `main` are not the normal path.

**Reason:** Review, conflict detection, and parallel work are safer when changes are isolated until they are ready.

## 2026-12-23 — Secrets and private chats stay out of Git

**Decision:** Credentials, API keys, `.env` files, private keys, and private AI conversation histories are never committed.

**Reason:** The repository is the shared team memory. Private or secret material does not belong there.

## Open questions

- What is Sniping-for-Gods supposed to do?
- Who are the users?
- What stack, hosting, and external services should the project use?
