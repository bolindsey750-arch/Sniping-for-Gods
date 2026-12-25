# Sniping for Gods

A Roblox RNG sniping and collecting game. Gods from every mythology stride through the Passage, from portal to portal. Snipe them from the balcony, let the Fates roll their size and variant, and show them off in your own temple.

**Status:** rebuilt from scratch on 2026-12-23. Automated tests pass and one player has checked it in Roblox Studio. It is not published. See [`docs/PROGRESS.md`](docs/PROGRESS.md).

## Build and play

1. Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in this folder.
2. Run `mkdir -p build && rojo build default.project.json -o build/SnipingForGods.rbxl`.
3. Open that file in Roblox Studio and press **Play**. The world looks empty until you do.

Run all tests with `tests/run_all.sh` (use Git Bash on Windows). No secrets or environment variables are needed.

## Guides

| Guide | For |
| --- | --- |
| [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md) | Studio and publishing |
| [`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md) | Adding gods, rifles, and zones |
| [`docs/ARCHIVE.md`](docs/ARCHIVE.md) | The earlier island game in Git history |
| [`docs/TESTING.md`](docs/TESTING.md) | Tests and the playtest checklist |

## Working together

This repository is the only official copy of the project, with a Git-synchronized shared memory system for AI-assisted development. Any developer can open this repo in Grok Build, Claude Code, Cursor, or Codex and read the same project state. Do not rely on private AI chat history.

### Start here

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

- `main` is the approved version of the game. Nobody commits to it directly.
- Each developer has a branch: `finn`, `bo` and `ted`. Open a pull request to `main` when something is ready. Both other developers approve it before it is merged.
- The full steps are under "Branches and approval" in [`AGENTS.md`](AGENTS.md).
- Fetch and synchronize with the latest `origin/main` before starting work and before pushing.
- Commit and push each meaningful change right away. Preserve other developers' work and resolve merge conflicts carefully.
- Never force-push or overwrite Git history.
- Keep shared memory accurate and committed with the work it describes.
- Never commit credentials, API keys, secrets, or private AI conversation histories.
