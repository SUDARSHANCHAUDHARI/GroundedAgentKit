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
cp "$SRC/hooks/"*.sh      "$DEST/.claude/hooks/"
cp "$SRC/agents/evaluator.md" "$DEST/.claude/agents/"
chmod +x "$DEST/.claude/hooks/"*.sh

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
