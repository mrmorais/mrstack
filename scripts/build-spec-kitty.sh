#!/usr/bin/env bash
set -euo pipefail

version="${1:?uso: scripts/build-spec-kitty.sh <versão do spec-kitty-cli>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
dest="$root/plugins/spec-kitty"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

uv venv --quiet --python ">=3.11" "$tmp/venv"
uv pip install --quiet --python "$tmp/venv/bin/python" "spec-kitty-cli==$version"
git init --quiet "$tmp/work"
(cd "$tmp/work" && "$tmp/venv/bin/spec-kitty" plugin build --target claude-code --output-dir "$tmp/out" --skip-validate)

bundle="$tmp/out/claude-code"
site="$("$tmp/venv/bin/python" -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')"
skills="$site/charter/offering/skills"
license="$site/spec_kitty_cli-$version.dist-info/licenses/LICENSE"
[[ -d "$skills" ]] || { echo "Skills não encontradas em $skills: o layout do pacote mudou." >&2; exit 1; }
[[ -f "$license" ]] || { echo "Licença não encontrada em $license." >&2; exit 1; }

# O bundle oficial só traz os comandos spec-kitty.*; as demais skills vêm do pacote.
for skill in "$skills"/*/; do
  [[ -f "$skill/SKILL.md" ]] && cp -R "${skill%/}" "$bundle/skills/"
done
find "$bundle" -name __pycache__ -type d -prune -exec rm -rf {} +
rm -rf "$bundle/agents" "$bundle/hooks"
cp "$license" "$bundle/LICENSE"

python3 - "$bundle/.claude-plugin/plugin.json" <<'PY'
import json, sys
path = sys.argv[1]
with open(path) as f:
    manifest = json.load(f)
for key in ("skills", "agents", "hooks"):
    manifest.pop(key, None)
manifest["license"] = "MIT"
with open(path, "w") as f:
    json.dump(manifest, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY

rm -rf "$dest"
mkdir -p "$(dirname "$dest")"
cp -R "$bundle" "$dest"
grep -m1 . "$dest/LICENSE"
echo "spec-kitty $version: $(find "$dest/skills" -name SKILL.md | wc -l) skills em $dest"
