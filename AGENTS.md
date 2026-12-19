# Agent Instructions for `agent-skills`

## Commit Policy (Important)
- **Always ask before committing.** Whenever you create or edit any skill in this repository (directly or via `~/.agents/skills/` or `~/.claude/skills/` symlinks), do **not** auto-commit or auto-push.
- After finishing edits, briefly summarize what changed and ask the user whether they want to commit (and push) the changes to `agent-skills`. They may want to keep experimental or local-only tweaks uncommitted.

## Skill Authoring Conventions
- Every skill lives under `skills/<skill-name>/SKILL.md` with lowercase hyphenated `name` and third-person `description` YAML frontmatter.
- Keep `SKILL.md` concise; put helper scripts in `scripts/` and bulky prompt templates or docs in `references/`.
- Keep all skills harness-agnostic so they work cleanly across Antigravity, Claude Code, Codex, and cloud sandboxes (gracefully skipping unavailable external tools).
