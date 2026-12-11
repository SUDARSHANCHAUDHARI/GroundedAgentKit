#!/usr/bin/env bash
# Adapted from anthropics/cwc-long-running-agents (Apache-2.0).
# SudarshanTechLabs — Android grounding harness.
# Records which evidence files the agent opened this session. verify-gate.sh
# consults this list before letting a feature be marked passing.
# Android evidence: emulator screenshots, Gradle test/lint reports, logcat dumps.
log="${VERIFY_READ_LOG:-${CLAUDE_PROJECT_DIR:-.}/.claude/.evidence-reads}"
path=$(cat | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
case "$path" in
  *screenshots/*|*.png|*-logcat.txt|*-console.txt|*/build/reports/*|*-test.txt)
    [ -f "$path" ] && echo "$path" >> "$log" ;;
esac
exit 0
