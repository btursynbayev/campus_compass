#!/usr/bin/env bash
set -euo pipefail

violations=0

while IFS= read -r file; do
  case "$file" in
    lib/core/api/*|lib/features/*/*_repository.dart) ;;
    *) printf '%s\n' "$file"; violations=1 ;;
  esac
done < <(rg -l --glob '*.dart' 'package:http' lib || true)

if rg -n --glob '*.dart' 'print\s*\(' lib; then
  violations=1
fi

if rg -n --glob '*.dart' 'catch\s*\([^)]*\)\s*\{\s*\}' lib; then
  violations=1
fi

if [[ -d lib/utils ]]; then
  printf '%s\n' 'lib/utils is not an allowed architecture folder.'
  violations=1
fi

exit "$violations"
