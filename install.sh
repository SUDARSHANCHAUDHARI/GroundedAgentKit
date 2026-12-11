#!/usr/bin/env bash
# Install the grounded-agent-kit into a target project.
# Copies hooks + evaluator, seeds PROGRESS.md, and PRINTS (does not clobber)
# the settings.json + CLAUDE.md merges so your existing config is never lost.
#
# Usage: ./install.sh /path/to/your/android/project
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/.claude-template"
DEST="${1:?Usage: ./install.sh /path/to/project}"
[ -d "$DEST" ] || { echo "No such project dir: $DEST"; exit 1; }

mkdir -p "$DEST/.claude/hooks" "$DEST/.claude/agents"
# Never overwrite a file the project already has; skip it and say so.
SKIPPED=()
for f in "$SRC/hooks/"*.sh "$SRC/agents/evaluator.md"; do
  case "$f" in *.sh) to="$DEST/.claude/hooks/$(basename "$f")" ;; *) to="$DEST/.claude/agents/$(basename "$f")" ;; esac
  if [ -e "$to" ]; then SKIPPED+=("$to"); continue; fi
  cp "$f" "$to"
  case "$to" in *.sh) chmod +x "$to" ;; esac
done

[ -f "$DEST/PROGRESS.md" ] || cp "$SRC/PROGRESS.template.md" "$DEST/PROGRESS.md"
[ -f "$DEST/feature-status.json" ] || echo '{}' > "$DEST/feature-status.json"

# gitignore the ephemeral evidence + control files
GI="$DEST/.gitignore"
touch "$GI"
ADDED=()
for pat in ".claude/.evidence-reads" "AGENT_STOP" "STEER.md" "NEXT_FINDINGS.md" "screenshots/" "*-logcat.txt"; do
  grep -qxF "$pat" "$GI" 2>/dev/null || { echo "$pat" >> "$GI"; ADDED+=("$pat"); }
done

echo "✔ Hooks + evaluator installed into $DEST/.claude/"
if [ ${#ADDED[@]} -gt 0 ]; then
  echo "✔ Appended to $GI (a tracked file — review before committing):"
  printf '    %s\n' "${ADDED[@]}"
fi
if [ ${#SKIPPED[@]} -gt 0 ]; then
  echo "⚠ Skipped (already exist, left untouched — diff against $SRC to merge by hand):"
  printf '    %s\n' "${SKIPPED[@]}"
fi
echo
echo "TWO MANUAL MERGE STEPS (kept manual so nothing is overwritten):"
echo "  1. Merge the hooks block from:  $SRC/settings.json"
echo "     into:                        $DEST/.claude/settings.json"
echo "  2. Append the conventions from: $SRC/CLAUDE.snippet.md"
echo "     to:                          $DEST/CLAUDE.md"
echo
echo "Then seed feature-status.json, e.g.:"
echo '  echo "{\"onboarding-screen\":{\"passes\":false}}" > '"$DEST/feature-status.json"
echo "and run the loop:  (cd $DEST && $(cd "$(dirname "$0")" && pwd)/loop.sh)"
