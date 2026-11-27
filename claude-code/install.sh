#!/usr/bin/env bash
# Installs one-glance for Claude Code: output style, check hook, settings.
# Usage: ./install.sh [--lang de] [--no-default] [--project DIR]
# --project DIR installs into DIR/.claude, so the mode travels with the repo
# (needed for Claude Code on the web, which never sees ~/.claude).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
claude="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
lang="en"
make_default=1
project=""
while [ $# -gt 0 ]; do
  case "$1" in
    --lang) lang="$2"; shift 2 ;;
    --no-default) make_default=0; shift ;;
    --project) project="$(cd "$2" && pwd)"; shift 2 ;;
    *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
done

hook_path="$claude/hooks/one-glance/glance_check.py"
if [ -n "$project" ]; then
  claude="$project/.claude"
  hook_path='$CLAUDE_PROJECT_DIR/.claude/hooks/one-glance/glance_check.py'
fi

mkdir -p "$claude/output-styles" "$claude/hooks/one-glance"
cp "$here/output-styles/one-glance.md" "$claude/output-styles/one-glance.md"
cp "$here/hooks/glance_check.py" "$claude/hooks/one-glance/glance_check.py"
chmod +x "$claude/hooks/one-glance/glance_check.py"
mkdir -p "$claude/one-glance"
cp "$here/../PATTERNS.md" "$claude/one-glance/PATTERNS.md"
cp "$here/../templates/glance-page.html" "$claude/one-glance/glance-page.html"
if [ -n "$project" ]; then
  # the style must point at the copies inside the repo
  python3 - "$claude/output-styles/one-glance.md" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
p.write_text(p.read_text().replace("~/.claude/one-glance/", ".claude/one-glance/"))
PY
fi

settings="$claude/settings.json"
[ -f "$settings" ] && cp "$settings" "$settings.bak-one-glance"
python3 - "$settings" "$hook_path" "$lang" "$make_default" <<'PY'
import json, sys
from pathlib import Path
path, script, lang, make_default = Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4] == "1"
cfg = json.loads(path.read_text()) if path.exists() else {}
hooks = cfg.setdefault("hooks", {})
for event, mode in (("Stop", "stop"), ("UserPromptSubmit", "prompt")):
    groups = hooks.setdefault(event, [])
    groups[:] = [g for g in groups if not any("glance_check.py" in h.get("command", "") for h in g.get("hooks", []))]
    groups.append({"hooks": [{"type": "command", "command": f'python3 "{script}" {mode}', "timeout": 10}]})
if lang != "en":
    cfg.setdefault("env", {})["ONE_GLANCE_LANG"] = lang
if make_default:
    cfg["outputStyle"] = "one-glance"
path.write_text(json.dumps(cfg, indent=2, ensure_ascii=False) + "\n")
PY

if [ -n "$project" ]; then
  echo "one-glance installed in $claude. Commit the .claude folder."
else
  echo "one-glance installed."
fi
[ "$make_default" = 1 ] && echo "Active in new sessions. Switch off: /output-style default" \
                        || echo "Switch on: /output-style one-glance"
