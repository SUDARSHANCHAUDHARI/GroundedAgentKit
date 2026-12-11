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

It also appends any missing ignore patterns for the loop's ephemeral files (`.claude/.evidence-reads`,
`AGENT_STOP`, `STEER.md`, `NEXT_FINDINGS.md`, `screenshots/`, `*-logcat.txt`) to `<project>/.gitignore`
and lists the ones it added. That edits a tracked file — review it before committing.

It **prints** (never clobbers) the two manual merges: a hooks block for `.claude/settings.json`
and a conventions snippet for `CLAUDE.md`. A hook or `evaluator.md` that already exists in the
target is skipped and listed, never overwritten.

## Usage

```bash
./install.sh /path/to/your/android/project
# do the two printed manual merges, then seed a feature:
echo '{"onboarding-screen":{"passes":false}}' > /path/to/project/feature-status.json
# run the loop from the project:
(cd /path/to/project && /path/to/grounded-agent-kit/loop.sh)
```

`loop.sh` runs builder → evaluator each iteration, feeding `NEEDS_WORK` findings back via
`NEXT_FINDINGS.md`, until no feature is `"passes": false` and the last verdict was `PASS`
(or `MAX_ITERS`, default 20).
Stop any time with `touch AGENT_STOP`.

## Requirements

- Bash, Git, and the Claude Code CLI (`claude`) on `PATH`
- A target project with a `.claude/` config (the installer scaffolds it)

## Credits & license

Adapted from [anthropics/cwc-long-running-agents](https://github.com/anthropics/cwc-long-running-agents)
(Apache-2.0). Licensed under the [Apache License 2.0](LICENSE); see [NOTICE](NOTICE) for attribution.
Part of the SudarshanTechLabs Tools collection.

Author: Sudarshan Kishor Chaudhari (SudarshanTechLabs) · Company: SudarshanTechLabs · © 2026 SudarshanTechLabs.

---

## About

I'm Sudarshan Kishor Chaudhari, a Senior Quality Engineer, Test Automation specialist, and AI systems builder based in Bangkok, Thailand.

I have 13+ years of experience in software quality engineering, working across SaaS, fintech, gaming, web, mobile, cloud, and digital signage platforms. My background combines hands-on test automation with QA leadership, test strategy, CI/CD, release quality, production investigation, and cross-platform validation.

Alongside my professional QA career, I run [SudarshanTechLabs](https://sudarshantechlabs.com/), my independent engineering and product lab where I design, build, test, and ship software across Android, web, AI, cybersecurity, developer tooling, and cross-platform applications.

### What I work on

- ⚙️ **Quality Engineering & Test Automation** — Playwright, Selenium, Cypress, Appium, API testing, automation frameworks, end-to-end testing, CI/CD, release gates, GitHub Actions, risk-based testing, and production validation
- 🤖 **AI Systems & Automation** — AI agents, multi-agent orchestration, MCP servers, AI-assisted QA, prompt tooling, developer workflows, automation systems, and Claude Code plugins
- 📱 **Mobile & Cross-Platform Applications** — Android applications built with Kotlin and Jetpack Compose, Google Play releases, automated build and publishing pipelines, and cross-platform development spanning iOS, web, Windows, and macOS
- 🌐 **Web Applications & Platforms** — Full-stack applications using Next.js, TypeScript, Firebase, Cloudflare, REST APIs, and modern web infrastructure
- 🛠️ **Developer Tooling & CLI Engineering** — Rust, Python, TypeScript, CLI utilities, multi-repository tooling, build automation, release tooling, and engineering productivity systems
- 🛡️ **Cybersecurity & Observability** — Threat detection, log analysis, security auditing, vulnerability assessment, monitoring, and security-focused developer tools
- 📺 **Digital Signage & Device Platforms** — Content validation, playback testing, device compatibility, production investigation, monitoring, and QA across diverse hardware and operating-system environments

My work sits at the intersection of quality engineering, automation, AI, and software development. I approach products with a QA mindset from the beginning: understanding failure modes, designing for testability, automating repetitive work, and building release confidence into the engineering process.

Through SudarshanTechLabs, I also build products and tools from idea to production, covering architecture, development, testing, CI/CD, release automation, monitoring, and ongoing maintenance.

🌐 [sudarshantechlabs.com](https://sudarshantechlabs.com/) · 💼 [LinkedIn](https://linkedin.com/in/sudarshan-chaudhari) · 🐙 [GitHub](https://github.com/SUDARSHANCHAUDHARI) · ✉️ [sunny.sudarshan@gmail.com](mailto:sunny.sudarshan@gmail.com)
