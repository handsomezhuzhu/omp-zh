#!/usr/bin/env bash
set -euo pipefail

if command -v omp >/dev/null 2>&1 && omp plugin list 2>/dev/null | grep -q 'omp-zh@'; then
  echo "omp-zh is already installed as an omp plugin; copying it to agent/extensions would load it twice." >&2
  echo "Run 'omp plugin uninstall omp-zh' first, or keep using the plugin." >&2
  exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/extensions"
agent="${HOME}/.omp/agent"
dest="$agent/extensions"
legacy="$dest/omp-slash-zh.ts"
backup="$agent/omp-slash-zh.ts.disabled"

mkdir -p "$dest"

if [[ -e "$legacy" || -L "$legacy" ]]; then
  if [[ ! -f "$legacy" && ! -L "$legacy" ]] || [[ -e "$backup" || -L "$backup" ]]; then
    echo "Move $legacy out of the extensions directory before installing." >&2
    exit 1
  fi
fi

mkdir -p "$dest/omp-zh"
cp "$src/omp-zh/pending-native.ts" "$dest/omp-zh/pending-native.ts"
cp "$src/omp-zh/usage.ts" "$dest/omp-zh/usage.ts"

for file in omp-zh.ts omp-zh.{settings,settings-extra,models,agents,agent-activity}.json; do
  cp "$src/$file" "$dest/$file"
  echo "installed $file"
done

if [[ -f "$legacy" || -L "$legacy" ]]; then
  mv -- "$legacy" "$backup"
  echo "Backed up the previous extension at $backup"
fi

echo
echo "Restart Tern or your omp session, then run /omp-zh to verify."
