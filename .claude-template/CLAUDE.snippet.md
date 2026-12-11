<!-- APPEND this block to the target project's CLAUDE.md. -->

## Long-running / grounded-agent conventions

### Always start here
Before anything else, read `PROGRESS.md` — it is your handoff from the previous session. If it doesn't exist, create it from `PROGRESS.template.md` and leave the sections empty. Then run `git log --oneline -10` to see what was just committed, and run `./gradlew assembleDebug` (or the project smoke test) once so you know you start from a working tree, not a broken handoff.

### One feature at a time
Work exactly one item from `PROGRESS.md` "In progress" per session. Finish it (tests passing, screenshot verified) before starting another. New task mid-session → add it to `PROGRESS.md` "Next", finish the current item first.

### Proof before passing (enforced)
A feature is only "passing" after you have:
1. Run it against a live emulator/device and captured evidence:
   - screenshot: `adb exec-out screencap -p > screenshots/<feature>.png`
   - and/or Gradle report: `./gradlew testDebugUnitTest` → `app/build/reports/tests/`
   - and/or logcat: `adb logcat -d > <feature>-logcat.txt`
2. Opened that evidence with the Read tool and confirmed it shows what it should.
3. Only then written the result into `feature-status.json`.

The `verify-gate` hook DENIES writes to `feature-status.json` until you have Read evidence this session. Do not try to route around it (no Bash `sed`/`jq` on that file).

### feature-status.json
Track each feature: `{ "<feature>": { "passes": false } }`. Flip to `true` only after evidence. The loop runner exits when no `"passes": false` remain and the last evaluator verdict was PASS (no `NEXT_FINDINGS.md`).

### Keep PROGRESS.md current
After each completed item: check it off, note what you learned, set what's next. Future sessions read this cold.

### Commit often
The Stop hook checkpoints tracked changes at session end (never on main/master). Also `git add` new source files and commit yourself at meaningful points with `feat:`/`fix:` messages.

### Operator controls
- `touch AGENT_STOP` halts all tool calls; `rm AGENT_STOP` resumes.
- Write to `STEER.md` to redirect mid-run. `OPERATOR STEERING:` messages outrank your current plan.
