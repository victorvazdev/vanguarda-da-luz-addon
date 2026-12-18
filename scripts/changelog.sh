#!/usr/bin/env bash
# Imprime o changelog de uma versão, lido de docs/curseforge.md:
#
#   ## Changelog da versão X.Y.Z
#
#   ```markdown
#   ### New
#   - ...
#   ```
#
# Uso: scripts/changelog.sh <versão>
# Sai com erro (e não imprime nada) se a seção não existir ou estiver vazia.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:?uso: scripts/changelog.sh <versão>}"
FILE="docs/curseforge.md"

TEXT="$(awk -v heading="## Changelog da versão $VERSION" '
  $0 == heading        { state = 1; next }
  state == 1 && /^```/ { state = 2; next }
  state == 2 && /^```/ { exit }
  state == 2           { print }
  state == 1 && /^## / { exit }
' "$FILE")"

if [ -z "$(printf '%s' "$TEXT" | tr -d '[:space:]')" ]; then
  echo "Changelog da versão $VERSION não encontrado (ou vazio) em $FILE." >&2
  echo "Adicione a seção '## Changelog da versão $VERSION' antes de criar a tag." >&2
  exit 1
fi

printf '%s\n' "$TEXT"
