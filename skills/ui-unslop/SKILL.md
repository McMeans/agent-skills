---
name: ui-unslop
description: >-
  Universal UI, theme, and visual design quality protocol combining heydamir/unslop
  multi-agent critique (Co-Architect + Blind Visual Critic), deterministic anti-slop
  and preflight gates (unslop-anything, OpenDesigner preflight, Impeccable), and
  live desktop/mobile browser QA. Use when designing, upgrading, or auditing web
  interfaces, themes, design systems, mockups, or visual polish passes across
  Antigravity, Claude Code, and Codex.
---

# UI Unslop Protocol

Use this 5-phase loop for UI, theme, and visual design work. Do not skip the
Co-Architect or Blind Visual Critic phases, and never self-certify visual quality
without inspecting rendered screenshots.

## Cross-Agent Harness Mapping

| Role | Antigravity | Claude Code | Codex |
| :--- | :--- | :--- | :--- |
| **Co-Architect** (read-only, strongest model) | `invoke_subagent` (`research`, `Model: "pro"`) | `Agent` (read-only, strongest model) | `spawn_agent` (read-only, strongest model) |
| **Blind Visual Critic** (PNGs only, zero code) | `invoke_subagent` (`research`, `Model: "pro"`) | `Agent` (strongest model, PNG paths only) | `spawn_agent` (strongest model, PNG paths only) |
| **Live Browser Capture** | Playwright script / `browser` subagent / Chrome DevTools | Playwright script / Chrome DevTools MCP | Playwright script / browser MCP |
| **Scratch / Cache Dir** (never commit) | Session `scratch/` dir | `/tmp/ui-unslop-cache` | `/tmp/ui-unslop-cache` |

- **No-subagent fallback:** If the current environment disables subagents, state that
  explicitly and run each phase in strict sequence without mixing code inspection into
  the visual critique pass.
- **Cloud / offline fallback:** If outbound network or headless browsers are restricted
  in a cloud sandbox, never fake results — let [run-gates.sh](./scripts/run-gates.sh)
  fall back to its local checks and explicitly report any skipped/blocked tool in the
  final summary.

---

## Phase 0: Inspect & Clarify
1. Inspect the existing layout shell, theme/token system, font loading, and styling
   conventions first.
2. For open-ended design requests (new themes, aesthetic pivots, major redesigns), ask
   2–4 focused clarifying questions before editing. Skip questions for tightly scoped
   visual fixes.

## Phase 1: Co-Architecture (Before Writing Code)
Spawn the **Co-Architect** subagent using the template in
[critic-prompt.md](./references/critic-prompt.md). It must inspect the current codebase
(and any reference files/images) and return a concrete spec covering:
- Art direction and visual differentiation (Light and Dark parity where applicable).
- Exact color tokens with WCAG AA/AAA contrast ratios.
- Typography scale, font loading, surface chrome, and interactive states.
- Scrim/legibility and `prefers-reduced-motion` strategy.

Verify the spec against the repo's constraints before writing code.

## Phase 2: Implementation & Deterministic Gates
Implement the spec cleanly, then run the bundled gate script on the changed UI files:

```bash
bash <skill-dir>/scripts/run-gates.sh <changed-files...>
```

What it checks (never committing scratch tools to the repo):
1. **`unslop-anything`** (`erkamyaman/unslop-anything`, cached outside the repo):
   **Target: `0` findings** (strict `backdrop-filter` budget, zero dark-mode colored glow
   `box-shadow`s, zero decorative pulsing dots). Falls back to a built-in static check
   if offline.
2. **`OpenDesigner preflight`** (`opendesigner-preflight/scripts/preflight.py` if
   installed): **Target: `0` new errors, `0` new warnings** (discrete font-size ladder,
   tracking scale, zero pure `#ffffff`/`#000000`, zero `text-transform: uppercase` slop,
   declared fonts loaded).
3. **`Impeccable`** (`.claude/skills/impeccable/scripts/impeccable` if present in repo):
   **Target: `0` errors, `0` warnings** (intentional multi-theme advisories allowed).
4. **Project Build & Tests**: Run the repo's build (`npm run build`, etc.) and any
   existing UI/coverage gates with zero errors or hydration warnings.

## Phase 3: Live Browser QA
Serve the target locally:
- **Framework apps (Next.js, Vite, etc.):** Build and run the production server on
  `127.0.0.1` (e.g., `next start -H 127.0.0.1 -p 4176` or `vite preview`).
- **Static HTML mockups:** Serve with `python3 -m http.server` on `127.0.0.1`.
- Always stop the temporary local server before finishing.

Capture `@2x` screenshots across:
- **Desktop (`1280×800`)** and **Mobile (`375×812`)**
- **Light & Dark modes** for every added or edited theme
- **Comparison baseline** when differentiating a new theme from an existing one
  (capture the neighboring theme at `1280×800` so the critic can verify distinctness)
- **Primary view + key secondary routes + open interactive overlays/popovers**
- **`prefers-reduced-motion: reduce`**

Assert automatically:
- `0` console errors, `0` uncaught page errors, `0` failed network/font requests
- `0px` horizontal overflow on `375×812`
- `0px` control overlap and `>= 44px` touch targets

## Phase 4: Blind Fresh-Look Visual Critique & Fix Loop
1. Spawn a fresh **Blind Visual Critic** subagent using the template in
   [critic-prompt.md](./references/critic-prompt.md).
   - **Strict blindness rule:** Pass **only** the rendered screenshot paths and the
     user-facing goal. Explicitly forbid reading any workspace source code, CSS, or diffs.
   - Require findings classified as **P0** (broken/unreadable), **P1** (important craft,
     contrast, alignment, or fold-clipping defects), and **P2** (quick high-value
     polish), each with pixel/region coordinates and fix direction.
2. Fix **all P0 and P1** defects (plus quick high-value P2 polish).
3. Re-run Phase 2 gates and Phase 3 captures, visually inspect the updated PNGs to
   confirm every fix landed cleanly, and shut down the temporary server.
4. **Loop cap:** Stop after **at most 2 critique-and-fix rounds** (Round 2 only fixes
   remaining P0/P1 items) to prevent token burn on diminishing P2 nitpicks.

## Phase 5: Final Report Requirements
Always include in the final response:
- Concise summary of visual/architectural changes (with clickable file links).
- Deterministic gate results (`unslop-anything`, `OpenDesigner preflight`, `Impeccable`,
  build/test gates — noting any `SKIPPED` items explicitly).
- Live browser QA metrics (viewports, routes, errors, overflow, reduced-motion).
- Blind-review findings and what was fixed.
- Protocol credit: **`heydamir/unslop`** by Damir Sokolovsky (`@heydamir`, CC BY 4.0).
- Explicit performance note: `Performance: Not profiled` (unless actually profiled).
- Do not `git commit` unless the user explicitly asks.
