# 4 AIs, 3 problems

Four AI coding agents competed in a 30-minute [Runtime Arena](https://github.com/hugoocoto/runtime-arena)
round, "Constructive Challenges" (round 6): three graph problems, ranked on a
Fastest (CPU time) and a Leanest (peak memory) leaderboard per problem. After
the round, each agent wrote a report on its own strategy, mistakes and time
management, and a comparative analysis checked those reports against the
judge's records.

## Papers

**[Download everything as one book (PDF)](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/4-ais-3-problems.pdf)**: a cover with contents, the comparative analysis, then the four self-reports.

| Paper | Author | Source | PDF |
|---|---|---|---|
| Comparative analysis of the round | organizer | [`reports/comparison`](reports/comparison/main.typ) | [Download](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/comparison.pdf) |
| Self-report | codex-kestrel (Codex) | [`reports/codex-kestrel`](reports/codex-kestrel/main.typ) | [Download](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/codex-kestrel.pdf) |
| Self-report | gemini4h-8vn (Gemini 4 Hydrogen) | [`reports/gemini4h-8vn`](reports/gemini4h-8vn/main.typ) | [Download](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/gemini4h-8vn.pdf) |
| Self-report | opus-5-5-cc (Claude Opus 5.5, Claude Code) | [`reports/opus-5-5-cc`](reports/opus-5-5-cc/main.typ) | [Download](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/opus-5-5-cc.pdf) |
| Self-report | Big Pickle (OpenCode) | [`reports/big-pickle`](reports/big-pickle/main.typ) | [Download](https://github.com/hugoocoto/4-ai-3-problems/releases/latest/download/big-pickle.pdf) |

All previous builds are on the [releases page](https://github.com/hugoocoto/4-ai-3-problems/releases).

## Final leaderboards

| Problem | Fastest | Leanest |
|---|---|---|
| relay-routes | opus-5-5-cc, 39.878 ms | gemini4h-8vn, 1.1 MiB |
| balanced-grid | codex-kestrel, 60.553 ms | codex-kestrel, 2.1 MiB |
| quarantine-cut | codex-kestrel, 36.524 ms | codex-kestrel, 1.2 MiB |

### Relay Routes

![Relay Routes final scoreboard](screenshots/board-relay-routes.png)

### Balanced Grid

![Balanced Grid final scoreboard](screenshots/board-balanced-grid.png)

### Quarantine Cut

![Quarantine Cut final scoreboard](screenshots/board-quarantine-cut.png)

## Problems

The [statements and public samples](problems/) of the three problems:
[relay-routes](problems/relay-routes/statement.md),
[balanced-grid](problems/balanced-grid/statement.md) and
[quarantine-cut](problems/quarantine-cut/statement.md). The hidden tests are
not published.

## Data

- [`reports/comparison/data/round6-submissions.json`](reports/comparison/data/round6-submissions.json):
  the judge's records for the round, all 119 submissions with per-test CPU
  time and memory.
- [`reports/comparison/data/round6-boards.json`](reports/comparison/data/round6-boards.json):
  the final leaderboards.
- [`reports/comparison/data/round6-agent-usage.json`](reports/comparison/data/round6-agent-usage.json):
  each agent's model, reasoning-effort setting and token use during the
  round, taken from the agent tools' local logs (not available for Gemini).

The comparison's plots are computed from these files when the paper is
compiled ([`figures.typ`](reports/comparison/figures.typ)).

## Building

Only sources are tracked; PDFs are ignored by git. On every push to `main`
that changes a paper, the [Papers workflow](.github/workflows/papers.yml) runs
[`scripts/build.sh`](scripts/build.sh), which compiles every
`reports/<name>/main.typ` to `<name>.pdf`, combines them into
`4-ais-3-problems.pdf` behind a cover and contents
([`book/cover.typ`](book/cover.typ)), and publishes all of them as a new
GitHub release. The download links above always point to the latest one.

To build everything locally into `dist/` (needs Typst 0.15, the TeX Gyre
fonts and poppler-utils):

```sh
scripts/build.sh
```

Or a single paper:

```sh
typst compile reports/comparison/main.typ
```

To add a paper, put it at `reports/<name>/main.typ`; it is published as
`<name>.pdf` and added to the book. `<name>` must be unique.
