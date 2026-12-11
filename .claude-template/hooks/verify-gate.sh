#!/usr/bin/env bash
# Adapted from anthropics/cwc-long-running-agents (Apache-2.0).
# SudarshanTechLabs — Android grounding harness.
#
# Denies any Write/Edit to the feature-status file unless the agent has opened
# at least one evidence file (emulator screenshot / Gradle test report / logcat)
# since the gate last fired. Forces "proof before passing".
#
# Teaching-grade, not a security boundary. Known gaps: only hooks Write/Edit
# (a Bash sed/jq rewrite bypasses it); basename match; any evidence read unlocks
# any row. Tighten per project if you rely on it hard.
log="${VERIFY_READ_LOG:-${CLAUDE_PROJECT_DIR:-.}/.claude/.evidence-reads}"
results="${RESULTS_FILE:-feature-status.json}"

input=$(cat)
target=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)

# Only guard the results file (anchor on path separator so foo-status.json doesn't match)
case "$target" in "$results"|*/"$results") ;; *) exit 0 ;; esac

if [ ! -s "$log" ]; then
  cat <<'JSON'
{"decision":"block","reason":"Cannot modify feature-status.json: no evidence Read this session. First Read an emulator screenshot (screenshots/*.png), a Gradle test report (app/build/reports/**), or a logcat dump (*-logcat.txt), then retry."}
JSON
  exit 0
fi
# consume the evidence so the next change needs fresh proof
: > "$log"
