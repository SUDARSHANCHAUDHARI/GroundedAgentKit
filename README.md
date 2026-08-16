<h1 align="center">grounded-agent-kit</h1>

<p align="center">A drop-in grounded build-loop harness for Android projects — builder → fresh evaluator → repeat, until every feature objectively passes.</p>

<p align="center">
  <img src="https://img.shields.io/badge/shell-bash-4EAA25?logo=gnubash&logoColor=white" alt="Bash">
  <img src="https://img.shields.io/badge/platform-macOS-000000?logo=apple" alt="macOS">
  <img src="https://img.shields.io/badge/version-1.0-6f42c1" alt="Version 1.0">
  <img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="Apache 2.0 license">
</p>

Installs a small, opinionated harness into an existing project so an agent can build features
unattended and only ever call something "done" once a **fresh-context evaluator** agrees.
Grounding beats sophistication: nothing passes without evidence.

## What it installs

`install.sh <project>` copies into `<project>/.claude/`:

- **hooks/** — `verify-gate.sh` (blocks "done" without evidence), `track-read.sh` (records what was actually read), `steer.sh` (mid-run steering via `STEER.md`), `kill-switch.sh` (`touch AGENT_STOP` to halt), `commit-on-stop.sh` (auto-commit at a clean stop)
- **agents/evaluator.md** — a skeptical, fresh-context reviewer that returns `PASS` / `NEEDS_WORK`
- **PROGRESS.md** — seeded from a template
- `feature-status.json` — `{ "feature": { "passes": false } }`

It **prints** (never clobbers) the two manual merges: a hooks block for `.claude/settings.json`
and a conventions snippet for `CLAUDE.md`.

## Usage

```bash
./install.sh /path/to/your/android/project
# do the two printed manual merges, then seed a feature:
echo '{"onboarding-screen":{"passes":false}}' > /path/to/project/feature-status.json
# run the loop from the project:
(cd /path/to/project && /path/to/grounded-agent-kit/loop.sh)
```

`loop.sh` runs builder → evaluator each iteration, feeding `NEEDS_WORK` findings back via
`NEXT_FINDINGS.md`, until no feature is `"passes": false` (or `MAX_ITERS`, default 20).
Stop any time with `touch AGENT_STOP`.

## Requirements

- Bash, Git, and the Claude Code CLI (`claude`) on `PATH`
- A target project with a `.claude/` config (the installer scaffolds it)

## Credits & license

Adapted from [anthropics/cwc-long-running-agents](https://github.com/anthropics/cwc-long-running-agents)
(Apache-2.0). Licensed under the [Apache License 2.0](LICENSE); see [NOTICE](NOTICE) for attribution.
Part of the SudarshanTechLabs Tools collection.

Author: Sudarshan Chaudhari · Company: SudarshanTechLabs · © 2026 SudarshanTechLabs.
