# Sniping-for-Gods

Collaborative repository with a Git-synchronized shared memory system for AI-assisted development.

Any developer can open this repo in Grok Build, Claude Code, Cursor, or Codex and read the same project state. Do not rely on private AI chat history.

## Start here

1. Read [`AGENTS.md`](AGENTS.md).
2. Read [`docs/PROJECT.md`](docs/PROJECT.md), [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), [`docs/DECISIONS.md`](docs/DECISIONS.md), and [`docs/PROGRESS.md`](docs/PROGRESS.md).
3. Read the latest files in [`docs/handoffs/`](docs/handoffs/).
4. Follow [`docs/workflows/start-session.md`](docs/workflows/start-session.md) before coding.
5. Follow [`docs/workflows/end-session.md`](docs/workflows/end-session.md) after significant work.

## Shared memory

| Path | Role |
| --- | --- |
| `AGENTS.md` | Universal AI instructions |
| `CLAUDE.md` | Claude Code adapter that imports `AGENTS.md` |
| `docs/` | Project goals, architecture, decisions, progress, workflows, and handoffs |
| `.agents/skills/` | Portable session skills for Codex, Cursor, and Grok Build |
| `.claude/skills/` | Claude Code session skills |
| `.cursor/` | Cursor rules, skills, and commands |
| `.grok/` | Grok Build rules, skills, and commands |

## Collaboration

- Use feature branches and pull requests.
- Keep shared memory accurate and committed with the work it describes.
- Never commit credentials, API keys, secrets, or private AI conversation histories.

Product goals and the technical stack are not defined yet. Record them in `docs/PROJECT.md` and `docs/DECISIONS.md` when they are decided.
