#!/usr/bin/env bash
# Adapted from anthropics/cwc-long-running-agents (Apache-2.0).
# Halt every tool call while ./AGENT_STOP exists.
# `touch AGENT_STOP` to engage; `rm AGENT_STOP` to resume.
if [ -e "${AGENT_STOP_FILE:-./AGENT_STOP}" ]; then
  cat <<'JSON'
{"decision":"block","reason":"Kill switch engaged: AGENT_STOP file exists. Agent is halted. Remove the file to resume."}
JSON
fi
