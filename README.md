# Claude skills

Personal [Agent Skills](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) for Claude Code (and other tools that read `SKILL.md`).

| Skill | What it does |
| --- | --- |
| [cronometer-custom-food](cronometer-custom-food/SKILL.md) | Creates or updates a custom food in Cronometer, with a sourced nutrition estimate when exact values aren't published. |
| [measured-uv-index](measured-uv-index/SKILL.md) | Reports the latest *measured* UV index from ARPANSA's live feed (Australia) and graphs measured vs clear-sky projected UV for the day. Includes PowerShell helpers. |

## Install

Copy a skill folder into `~/.claude/skills/` (personal) or `.claude/skills/` in a project, then invoke it with `/skill-name` or let Claude pick it up from its description.

## Notes

- `measured-uv-index` scripts need Windows PowerShell (the graph script uses `System.Drawing`). UV data is courtesy of [ARPANSA](https://uvdata.arpansa.gov.au/); the graph uses the undocumented API behind their official live chart.
- `cronometer-custom-food` drives the Cronometer website through whatever browser tool is available; it never signs in for you.
