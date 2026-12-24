# Start a coding session

Platform-independent procedure. Every supported agent must follow this before coding.

## Steps

1. Confirm you are in a clone of the shared GitHub repository, not another copy of the project (`git remote -v`), then check the working tree and current branch: `git status` and `git branch --show-current`.
2. Fetch and synchronize with the latest shared branch:
   - `git fetch origin`
   - `git log --oneline -20`
   - `git status -sb`
   - Switch to the branch of the developer you are helping (`isaac`, `bo` or `ted`) and bring it up to date with `git pull`. If you do not know which developer that is, ask.
   - Merge the latest `origin/main` into that branch.
   - If local uncommitted work would be overwritten, stop and preserve it before merging.
3. Read shared instructions and project docs:
   - `AGENTS.md`
   - `CLAUDE.md` when using Claude Code
   - `docs/PROJECT.md`
   - `docs/ARCHITECTURE.md`
   - `docs/DECISIONS.md`
   - `docs/PROGRESS.md`
   - `docs/TESTING.md` before running or changing tests
4. Read the newest files in `docs/handoffs/`. Skip `README.md` and `TEMPLATE.md` unless you need the format.
5. Identify work already done or underway by other developers. Check open branches and pull requests when that information is available.
6. Compare the user request with existing work. Continue or review existing work instead of duplicating it.
7. Stay on that developer's branch, or create a feature branch for separate work. Never work directly on `main`.
8. If shared docs conflict with the code or with Git history, trust the repository state, then correct the docs before finishing.

## Stop and ask when

- Product goals required for the task are still undefined
- Another developer already appears to be doing the same work
- Required secrets or environment access are missing

Do not invent missing requirements to unblock yourself.
