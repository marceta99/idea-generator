# IdeaGenerator

Nightly routine that researches mobile-app ideas for one target group and posts the best ones to Discord at ~07:00.

## Where the logic is

- `config.md`: the ONLY thing the user changes: group, subsegment, optional focus, start, days, times, counts, backlog of future groups. Local only, not in git; created from `config.example.md`.
- `docs/contracts.md`: binding file formats (config fields, researcher/advocate/report JSON, Discord message format).
- `prompts/judge.md`: the nightly flow (round 1 researchers, round 2 diversity researchers, round 3 devil's advocates, scoring, report, history).
- `prompts/researcher.md`, `prompts/devils-advocate.md`: subagent prompts.
- `scripts/send-discord.ps1`: posts `reports/<date>-<slug>.json` to the webhook in `.env` (never print or commit `.env`).
- `groups/<slug>/history.md` + `sources.md`: memory per group, so ideas are not repeated.
- `.claude/skills/idea-start/SKILL.md`: the `/idea-start` command (validates `config.md`, creates or updates the two scheduled tasks).
- Not in git (personal data): `config.md`, `.env`, `reports/` (except `sample.json`), `groups/` (except `_template`).

## Scheduling

Two local scheduled tasks (Claude desktop app, "Scheduled" in the sidebar):
- `idea-nightly` (02:00): executes `prompts/judge.md`.
- `idea-send` (07:00): runs `scripts/send-discord.ps1`.

They run daily forever. The series window in `config.md` (`start <= D < start + days`) decides whether a night does anything, so starting a new group = edit `config.md` + run `/idea-start` (it updates the same two tasks; never create duplicates). To run a brief immediately, execute `prompts/judge.md` in-session, then the send script.
