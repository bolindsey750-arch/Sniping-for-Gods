# End a coding session

Platform-independent procedure. Every supported agent must follow this after significant work.

Significant work includes a completed feature, a bug fix, a documentation or architecture change, or any session another developer would need context to continue.

Do not save commits and pushes for this procedure. Push each meaningful change as soon as it is ready, and use these steps to close the session.

## Steps

1. Re-read `docs/PROGRESS.md` and the latest handoffs so the close-out notes match current shared memory.
2. Run `tests/run_all.sh`. Note in the handoff what was run, what was checked in Roblox Studio, and what was not checked.
3. Update shared docs so they match the repository:
   - `docs/PROGRESS.md` for status, bugs, and next tasks
   - `docs/PROJECT.md` if goals or requirements changed
   - `docs/ARCHITECTURE.md` if structure, dependencies, or runtime design changed
   - `docs/DECISIONS.md` if a technical choice was accepted or reopened
4. Create a new handoff file from `docs/handoffs/TEMPLATE.md`.
   - Filename: `docs/handoffs/YYYY-MM-DD-<agent>-<short-topic>.md`
   - Example: `docs/handoffs/2026-12-23-cursor-session-memory.md`
   - Do not overwrite another session's handoff.
5. Confirm the handoff includes:
   - Summary of changes
   - Decisions
   - Modified files
   - Testing results
   - Unresolved issues
   - Recommended next steps
6. Scan the diff for secrets, `.env` files, credentials, and private conversation logs. Remove any that appear.
7. Fetch `origin` and synchronize with the latest remote branch before pushing. Merge `origin/main` when the remote moved, and preserve other developers' work. Resolve conflicts carefully.
8. Commit the work and the memory updates. Push your developer's branch without force. Never push to `main`. When the work is ready for the group, open or update a pull request to `main` and leave the approval to the other two developers.
9. Confirm nothing important exists only on your computer or in the conversation.

## Keep memory accurate

- Write facts, not chat transcripts.
- Keep docs concise. Move session detail into the handoff.
- If a previous progress note is now wrong, correct it.
