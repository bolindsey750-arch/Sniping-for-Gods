---
name: end-session
description: End a Sniping-for-Gods coding session by writing a handoff, updating shared project docs, and keeping Git memory accurate. Use after significant work.
---

# End session

Follow the canonical procedure in `docs/workflows/end-session.md`.

1. Update `docs/PROGRESS.md` and any other docs whose facts changed.
2. Write a new handoff from `docs/handoffs/TEMPLATE.md`.
3. Confirm the handoff covers changes, decisions, modified files, testing, unresolved issues, and next steps.
4. Scan for secrets and private conversation logs before committing.
5. Fetch and synchronize with the latest remote branch, then commit and push. Push to your developer's own branch, never to `main`. Open a pull request when the work is ready for the group.

If `docs/workflows/end-session.md` and this skill ever differ, follow the workflow file and update this skill to match.
