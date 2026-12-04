# Contracts (shared by all parts)

Project root: the folder that contains `config.md`, `prompts/` and `scripts/` (all paths below are relative to it).

## Files

| path | written by | read by |
|---|---|---|
| `config.md` (copy of `config.example.md`, not in git) | user | judge, idea-start skill, send script |
| `groups/<slug>/history.md` | judge | judge (passes avoid-list to researchers) |
| `groups/<slug>/sources.md` | judge | judge (passes known sources to researchers) |
| `prompts/researcher.md` | — | judge (as subagent prompt) |
| `prompts/judge.md` | — | nightly scheduled task |
| `reports/<YYYY-MM-DD>-<slug>.json` | judge | `scripts/send-discord.ps1` |
| `reports/<YYYY-MM-DD>-<slug>.md` | judge | user (human-readable, full reasoning) |
| `.env` (`DISCORD_WEBHOOK_URL=`) | user | send script |

`<slug>` = kebab-case of `group` + (`subsegment` if set), ASCII only (č/ć→c, š→s, ž→z, đ→dj). Example: `penzioneri`, `penzioneri-65-koji-puse`.
`<YYYY-MM-DD>` = the date of the MORNING the report is sent (the nightly run at 02:00 on day D writes date D).

## config.md fields

`group`, `subsegment` (may be empty), `focus` (optional; a theme or solution direction the user has in mind, which every idea must fit), `start` (YYYY-MM-DD, first morning), `days`, `analysis_time` (HH:MM), `send_time` (HH:MM), `ideas` (max ideas sent), `candidates` (round 1 researchers), `candidates_round2` (round 2 researchers pushed into new areas; 0 = skip), `advocates` (finalists sent to a devil's advocate in round 3). Format: `key: value` lines.

## Night flow

Round 1: `candidates` researchers → Round 2: `candidates_round2` researchers with round 1's problem areas in `avoid` → judge first ranking → Round 3: one devil's advocate (`prompts/devils-advocate.md`) per top `advocates` finalists → judge re-score, link check, pick ≤ `ideas`.

Series is active on date D when `start <= D < start + days`.

## Researcher input (passed by judge in the subagent prompt)

```
group, subsegment, focus, today, known_sources[] (name+url), avoid[] (problem strings from history.md)
```

## Researcher output (one JSON object, last thing in its reply, in a ```json fence)

```json
{
  "problem": "one sentence",
  "evidence": [{"url": "...", "quote": "short quote or paraphrase"}],
  "sources_found": [{"name": "r/retirement", "url": "...", "why": "..."}],
  "competitors": [{"name": "...", "url": "...", "offers": "...", "gap": "what users complain is missing"}],
  "solution": "the mobile app idea",
  "differentiator": "why ours is different",
  "monetization": "model + rough price",
  "wtp_evidence": [{"url": "...", "note": "..."}],
  "mvp_difficulty_self": 6,
  "rejected_ideas": [{"idea": "...", "why": "..."}],
  "rejected_problems": [{"problem": "...", "why": "..."}]
}
```

## Devil's advocate output (one JSON object, last thing in its reply)

```json
{
  "idea_title": "...",
  "verdict": "kill | weaken | survive",
  "strongest_argument": "one sentence",
  "missed_competitors": [{"name": "...", "url": "...", "overlap": "..."}],
  "traction": [{"name": "...", "url": "...", "metric": "..."}],
  "counter_evidence": [{"url": "...", "note": "..."}],
  "risks": ["..."]
}
```

## Report JSON (`reports/<date>-<slug>.json`)

```json
{
  "date": "2026-11-30",
  "group": "penzioneri",
  "subsegment": "",
  "series_day": 1,
  "series_days": 3,
  "ideas": [
    {
      "title": "short name",
      "problem": "...",
      "existing_solutions": "CalCount – offers X, missing Y",
      "our_solution": "... and how it differs",
      "sources": ["https://...", "https://..."],
      "difficulty": 6,
      "success": 7,
      "success_reason": "one sentence",
      "independent_hits": 2
    }
  ],
  "rejected": [{"title": "...", "reason": "one sentence"}],
  "recommendation": "one or two sentences"
}
```

`difficulty` and `success` are 1–10 integers given by the judge. `ideas` may be empty.

## Discord message per idea (exact field order)

```
## 💡 Ideja <k>/<n> – <title>

🎯 **Ciljna grupa**
<group> – <subsegment>

😣 **Problem**
<problem>

🏪 **Postojeća rešenja**
<existing_solutions>

✨ **Naše rešenje**
<our_solution>

🔗 **Izvori**
• [<host>](<url1>)
• [<host>](<url2>)

🛠️ **Težina implementacije:** <difficulty>/10
📈 **Verovatnoća uspeha:** <success>/10
> <success_reason>
━━━━━━━━━━━━━━━━━━━━━━━━
```

Links are masked with `<...>` inside, so Discord shows no previews. Every message ends with a divider. Max 2000 chars per message; sources are dropped first, then text is cut with "…".
