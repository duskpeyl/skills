# Skills

Personal agent skills (`SKILL.md` folders) that work in Claude Code, Codex, and other tools that read the [Agent Skills](https://agentskills.io) format.

| Skill | What it does |
| --- | --- |
| [cronometer-custom-food](cronometer-custom-food/SKILL.md) | Creates or updates a custom food in Cronometer, with a sourced nutrition estimate when exact values aren't published. |
| [measured-uv-index](measured-uv-index/SKILL.md) | Reports the latest *measured* UV index from ARPANSA's live feed (Australia) and graphs measured vs clear-sky projected UV for the day. Includes PowerShell helpers. |

## Install

Copy a skill folder into your tool's skills directory:

- **Claude Code:** `~/.claude/skills/` (personal) or `.claude/skills/` in a project
- **Codex:** `~/.codex/skills/`

Then invoke it by name (for example `/measured-uv-index`) or let the agent pick it up from its description.

## Notes

- `measured-uv-index` scripts need Windows PowerShell (the graph script uses `System.Drawing`). UV data is courtesy of [ARPANSA](https://uvdata.arpansa.gov.au/); the graph uses the undocumented API behind their official live chart. `agents/openai.yaml` is Codex display metadata.
- `cronometer-custom-food` drives the Cronometer website through whatever browser tool is available; it never signs in for you.
