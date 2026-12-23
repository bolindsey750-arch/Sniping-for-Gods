# Start a coding session

Platform-independent procedure. Every supported agent must follow this before coding.

## Steps

1. Confirm the working tree and current branch: `git status` and `git branch --show-current`.
2. Fetch and review recent history:
   - `git fetch origin`
   - `git log --oneline -20`
   - `git status -sb`
3. Read shared instructions and project docs:
   - `AGENTS.md`
   - `CLAUDE.md` when using Claude Code
   - `docs/PROJECT.md`
   - `docs/ARCHITECTURE.md`
   - `docs/DECISIONS.md`
   - `docs/PROGRESS.md`
4. Read the newest files in `docs/handoffs/`. Skip `README.md` and `TEMPLATE.md` unless you need the format.
5. Identify work already done or underway by other developers. Check open branches and pull requests when that information is available.
6. Compare the user request with existing work. Continue or review existing work instead of duplicating it.
7. Create or switch to a feature branch for the task. Do not start new work directly on `main`.
8. If shared docs conflict with the code or with Git history, trust the repository state, then correct the docs before finishing.

## Stop and ask when

- Product goals required for the task are still undefined
- Another developer already appears to be doing the same work
- Required secrets or environment access are missing

Do not invent missing requirements to unblock yourself.
