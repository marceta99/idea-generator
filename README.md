# IdeaGenerator

Every night, a team of Claude agents researches real problems of one target group (Reddit, forums, app-store reviews), proposes mobile-app ideas, attacks them with a devil's advocate, verifies the sources, and posts the best ideas to a Discord channel in the morning.

Runs on the scheduled tasks of the Claude desktop app (Windows, PowerShell for the Discord script). Discord messages are in Serbian; edit `scripts/send-discord.ps1` to change them.

## Setup

1. Copy `config.example.md` to `config.md` and fill in `group`, optional `subsegment` and `focus`, and `start`.
2. Copy `.env.example` to `.env` and paste your Discord webhook URL (channel > Edit Channel > Integrations > Webhooks > New Webhook).
3. Open this folder in Claude Code (desktop app) and run `/idea-start`. It validates the config and creates two daily tasks: research at night, Discord post in the morning.

Your `config.md`, `.env`, `reports/` and `groups/` stay local (gitignored). How it works: `CLAUDE.md` and `docs/contracts.md`.
