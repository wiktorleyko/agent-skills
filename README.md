# Agent Skills

Personal collection of `SKILL.md` agent skills for Antigravity, Claude Code, Codex, and T3 Code.

## Sources & Included Skills (20)

| Pack | Source | Skills |
| :--- | :--- | :--- |
| **KiStack (KiCad)** | https://github.com/BackplaneWorks/kistack | `bom`, `export`, `footprint`, `gerbers`, `layout`, `layout-placement`, `panelize`, `pcb`, `pcb-product-render`, `schematic`, `symbol` |
| **FreeCAD Skills** | https://github.com/glotoff/freecad-skills | `freecad-user`, `freecad-power-user`, `freecad-developer` |
| **OpenFOAM Suite** | https://github.com/swtbkim/openfoam-claude-suite | `of-setup`, `of-sim`, `of-post`, `of-doctor` |
| **i-have-adhd** | https://github.com/ayghri/i-have-adhd | `i-have-adhd` |
| **Custom (local)** | *(maintained in this repo)* | `leniwy-student` |

All upstream metadata lives in `sources.json`.

## Usage

* **Sync to all local agents** (Antigravity, Claude, Codex, `~/.agents/skills`):
  ```sh
  ./sync.sh
  ```
* **Pull latest upstream updates** (and optionally sync immediately):
  ```sh
  ./update.sh
  ./update.sh --sync
  ```
* **Install from GitHub** (once pushed):
  ```sh
  npx skills add <your-github-username>/agent-skills
  ```
