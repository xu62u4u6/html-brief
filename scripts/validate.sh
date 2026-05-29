#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required=(
  "$ROOT/SKILL.md"
  "$ROOT/README.md"
  "$ROOT/references/PATTERNS.md"
  "$ROOT/templates/blocks/table.html"
  "$ROOT/templates/blocks/classification-diagnostics.html"
  "$ROOT/templates/blocks/flowchart.html"
  "$ROOT/templates/blocks/experiment.html"
  "$ROOT/templates/blocks/range-slider.html"
  "$ROOT/examples/experiment-report.html"
)

for file in "${required[@]}"; do
  test -f "$file" || { echo "missing: $file" >&2; exit 1; }
done

if command -v node >/dev/null 2>&1; then
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  python3 - "$ROOT" "$tmpdir" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys

root = Path(sys.argv[1])
tmp = Path(sys.argv[2])

class ScriptExtractor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_script = False
        self.buffer = []
        self.scripts = []

    def handle_starttag(self, tag, attrs):
        if tag == "script" and "src" not in dict(attrs):
            self.in_script = True
            self.buffer = []

    def handle_endtag(self, tag):
        if tag == "script" and self.in_script:
            self.scripts.append("".join(self.buffer))
            self.in_script = False

    def handle_data(self, data):
        if self.in_script:
            self.buffer.append(data)

for source in sorted(root.glob("templates/blocks/*.html")) + sorted(root.glob("examples/*.html")):
    parser = ScriptExtractor()
    parser.feed(source.read_text())
    for index, script in enumerate(parser.scripts):
        out = tmp / f"{source.stem}-{index}.js"
        out.write_text(script)
        print(out)
PY
  while IFS= read -r js; do
    node --check "$js" >/dev/null
  done < <(find "$tmpdir" -name '*.js' -type f | sort)
fi

echo "html-brief validation passed"
