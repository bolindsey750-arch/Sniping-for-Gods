# Architecture

## Current state

There is no application code yet. The repository currently contains collaboration docs, agent instructions, and Git ignore rules.

## Repository structure

```
.
├── AGENTS.md                 # Universal AI instructions
├── CLAUDE.md                 # Claude Code adapter; imports AGENTS.md
├── README.md
├── .gitignore
├── docs/
│   ├── PROJECT.md
│   ├── ARCHITECTURE.md
│   ├── DECISIONS.md
│   ├── PROGRESS.md
│   ├── workflows/            # Platform-independent session procedures
│   └── handoffs/             # One Markdown file per significant session
├── .agents/skills/           # Portable skills (Codex, Cursor, Grok Build)
├── .claude/skills/           # Claude Code skills
├── .cursor/                  # Cursor rules, skills, commands
└── .grok/                    # Grok Build rules, skills, commands
```

## Dependencies

None yet.

## Runtime architecture

Not yet defined. Do not invent services, databases, or frameworks in this file.

## Shared memory architecture

Project knowledge lives in Git, not in any agent's private conversation store.

- `AGENTS.md` is the instruction source of truth.
- `CLAUDE.md` imports `AGENTS.md` so Claude Code loads the same rules.
- `docs/` holds durable project facts.
- `docs/handoffs/` stores session context in separate files to reduce merge conflicts.
- Native skills and commands for each agent point at `docs/workflows/` instead of copying a second procedure.

## How to update this file

When application code, dependencies, or folder structure appear, replace the "no application code" statements with the real layout, runtime pieces, and how to build, test, and run the project.
