# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an experiment workspace — a blank slate for testing ideas, learning, and prototyping. There is no fixed framework, language, or architecture. The repository is intentionally minimal so it can grow in any direction.

### Current State

- **Repository root**: `/home/user/experiment`
- **Primary branch**: `master` (remote tracks `main` on origin)
- **Files**: `CLAUDE.md`, `README.md`, `.gitignore` — no application code yet
- **No build system, CI/CD, or test infrastructure** is configured

## Repository Structure

```
experiment/
├── .gitignore       # Ignores OS files, editor dirs, logs, temp files
├── CLAUDE.md        # This file — AI assistant guidance
└── README.md        # Brief project description
```

As experiments are added, organize them into subdirectories:

```
experiment/
├── python-api/      # Example: a Python experiment
│   ├── main.py
│   ├── requirements.txt
│   └── README.md
├── node-cli/        # Example: a Node.js experiment
│   ├── index.js
│   ├── package.json
│   └── README.md
└── ...
```

Each experiment directory should be self-contained with its own dependencies, build instructions, and (optionally) its own README.

## Conventions and Guidelines

### Code Organization

- **One directory per experiment** — keep unrelated experiments isolated
- **No monolithic structure** — avoid mixing experiment code at the repo root
- Place shared utilities in a `shared/` or `lib/` directory only if reuse is clear and justified

### File Naming

- Use lowercase with hyphens for directories: `my-experiment/`
- Follow the idiomatic naming convention of whatever language is being used (e.g., `snake_case.py` for Python, `camelCase.js` for JavaScript)

### Dependencies

- Never commit `node_modules/`, `venv/`, `__pycache__/`, or other generated/dependency directories
- Update `.gitignore` when adding a new language or toolchain
- Pin dependency versions where practical (e.g., `requirements.txt` with pinned versions, `package-lock.json`)

## Git Workflow

This workspace uses a simple git workflow:

```bash
git status                    # Check current changes
git add <specific-files>      # Stage specific files (preferred over `git add .`)
git commit -m "message"       # Commit with a clear, descriptive message
git log --oneline             # View commit history
```

### Commit Messages

- Use imperative mood: "Add feature" not "Added feature"
- Keep the subject line under 72 characters
- Reference the experiment directory when relevant: "Add initial Python API experiment"

### Branching

- Feature work happens on branches prefixed with `claude/`
- The `master` branch should stay stable

## Adding Language-Specific Tooling

When starting a new experiment with a specific language:

| Language | Setup Command | Key Config File |
|---|---|---|
| Node.js / TypeScript | `npm init -y` | `package.json` |
| Python | `python -m venv venv && source venv/bin/activate` | `requirements.txt` |
| Go | `go mod init <module-name>` | `go.mod` |
| Rust | `cargo init` | `Cargo.toml` |

After initializing, update `.gitignore` with language-specific ignores (e.g., `node_modules/`, `venv/`, `target/`).

## Testing

No global test framework is configured. Each experiment should define its own testing approach:

- **Python**: `pytest` or `unittest`
- **Node.js**: `jest`, `vitest`, or `node --test`
- **Go**: `go test ./...`
- **Rust**: `cargo test`

Document how to run tests in the experiment's own README or as a script in `package.json` / `Makefile`.

## Notes for AI Assistants

- **Read before editing** — always read existing files before modifying them
- **Keep it simple** — this is an experiment workspace; avoid over-engineering
- **Be self-contained** — each experiment should work independently
- **Update this file** — when adding significant new tooling or conventions, update CLAUDE.md to reflect the change
- **Update .gitignore** — when introducing a new language or build tool, add its generated/dependency paths to `.gitignore`
- **Prefer minimal changes** — don't refactor or "improve" code that isn't part of the current task
