# Session handoffs

Each significant coding session writes one new Markdown file in this folder. Handoffs preserve context for the next developer and the next AI agent without sharing private chat history.

## Rules

- Copy `TEMPLATE.md` to a new file. Do not edit the template into a session log.
- Filename: `YYYY-MM-DD-<agent>-<short-topic>.md`
- Use a short agent name such as `grok-build`, `claude-code`, `cursor`, or `codex`.
- One session, one new file. This avoids merge conflicts when several people finish work together.
- Do not put secrets, credentials, or private conversation transcripts in a handoff.
- After writing a handoff, update `docs/PROGRESS.md` and any other docs whose facts changed.

## Reading order for a new session

1. Sort this folder by date.
2. Read the newest handoffs first.
3. Then read `docs/PROGRESS.md` for the rolled-up status.
