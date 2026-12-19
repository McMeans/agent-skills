# agent-skills

Personal universal Agent Skills for **Antigravity**, **Claude Code**, and **OpenAI Codex** (local and cloud sessions).

## Skills

| Skill | Description |
| :--- | :--- |
| [`ui-unslop`](./skills/ui-unslop/SKILL.md) | 5-phase UI, theme, and visual design quality protocol combining `heydamir/unslop` multi-agent critique (Co-Architect + Blind Visual Critic), deterministic gates (`unslop-anything`, `OpenDesigner preflight`, `Impeccable`), and live desktop/mobile browser QA. |

## Install

### Local (single source of truth via symlinks)
```bash
git clone https://github.com/McMeans/agent-skills.git
cd agent-skills
./install.sh
```
This symlinks every skill in `skills/*` into `~/.agents/skills/` (Antigravity & Codex) and `~/.claude/skills/` (Claude Code). Edits made locally in `~/.agents/skills/<name>` edit this repo directly.

### Cloud Sessions & One-Line Install
- **Cross-agent CLI (`npx skills`):**
  ```bash
  npx skills add McMeans/agent-skills --skill ui-unslop -y
  ```
- **Codex Cloud / container setup script:**
  ```bash
  git clone --depth 1 https://github.com/McMeans/agent-skills.git /tmp/agent-skills && /tmp/agent-skills/install.sh
  ```
- **Claude.ai / Claude Desktop / Claude Code Web:**
  Zip a skill folder (`cd skills && zip -r ui-unslop.zip ui-unslop`) and upload it under **Settings → Capabilities → Skills**.

## Credits
- `ui-unslop` incorporates the multi-agent anti-slop discipline of [`heydamir/unslop`](https://github.com/heydamir/unslop) by Damir Sokolovsky (`@heydamir`, CC BY 4.0) and runs deterministic checks from [`erkamyaman/unslop-anything`](https://github.com/erkamyaman/unslop-anything), OpenDesigner Preflight, and Impeccable when available.
