#!/usr/bin/env bash
# Grounded build loop for Android — SudarshanTechLabs.
# Adapted from anthropics/cwc-long-running-agents (Apache-2.0).
#
# Runs builder -> fresh evaluator -> feed findings back, until every feature in
# feature-status.json is "passes": true. Stop any time with `touch AGENT_STOP`.
#
# Usage: run from a project that already has .claude/ (via install.sh) and a
# feature-status.json seeded with { "feat": { "passes": false }, ... }.
set -uo pipefail

RESULTS="${RESULTS_FILE:-feature-status.json}"
MAX_ITERS="${MAX_ITERS:-20}"
# A non-number makes the -gt test below error out (false), so the cap would never fire.
case "$MAX_ITERS" in ''|*[!0-9]*) echo "MAX_ITERS must be a whole number, got: $MAX_ITERS"; exit 1 ;; esac

[ -f "$RESULTS" ] || { echo "No $RESULTS — seed it first, e.g. echo '{\"first-feature\":{\"passes\":false}}' > $RESULTS"; exit 1; }

# True when the verdict's first line is the word PASS, allowing markdown or punctuation
# around it (**PASS**, `PASS`, PASS.). PASSED_WITH_ERRORS or NOT PASS do not count.
is_pass() {
  local first
  first=$(printf '%s\n' "$1" | head -1 | tr -d '\r')
  first="${first#"${first%%[[:alnum:]_]*}"}"
  first="${first%"${first##*[[:alnum:]_]}"}"
  [ "$first" = "PASS" ]
}

i=0
# NEXT_FINDINGS.md exists only while the last verdict was not PASS, so the loop cannot exit on
# the builder's own "passes": true flip while the evaluator's findings are unresolved.
while grep -q '"passes": *false' "$RESULTS" || [ -f NEXT_FINDINGS.md ]; do
  i=$((i+1))
  [ "$i" -gt "$MAX_ITERS" ] && { echo "Hit MAX_ITERS=$MAX_ITERS; stopping."; break; }
  [ -e AGENT_STOP ] && { echo "AGENT_STOP present; stopping."; break; }

  echo "── iteration $i · builder ─────────────────────────────"
  START_PROMPT="Read PROGRESS.md and build the next unfinished feature per CLAUDE.md."
  [ -f NEXT_FINDINGS.md ] && START_PROMPT="Read PROGRESS.md and NEXT_FINDINGS.md, then fix the findings and finish the current feature per CLAUDE.md."
  claude -p "$START_PROMPT"

  echo "── iteration $i · evaluator ───────────────────────────"
  VERDICT=$(claude --agent evaluator -p "Review the most recent commit against its acceptance criteria in PROGRESS.md. Verdict first line: PASS or NEEDS_WORK.")
  echo "$VERDICT"

  if is_pass "$VERDICT"; then
    rm -f NEXT_FINDINGS.md
  else
    printf '%s\n' "$VERDICT" > NEXT_FINDINGS.md
  fi
done

echo "Loop done after $i iteration(s). Remaining false rows:"
grep '"passes": *false' "$RESULTS" || echo "  none."
if [ -f NEXT_FINDINGS.md ]; then
  echo "Last verdict was not PASS — unresolved findings in NEXT_FINDINGS.md."
elif ! grep -q '"passes": *false' "$RESULTS"; then
  echo "All features pass and the last verdict was PASS."
fi
