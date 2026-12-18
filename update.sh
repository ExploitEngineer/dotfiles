#!/usr/bin/env bash
# Copy every tracked dotfile from $HOME back into the repository.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
git ls-files -z -- '*/.*' | while IFS= read -r -d '' file; do
  live=$HOME/${file#*/}
  if [[ -f $live ]]; then
    cp -a "$live" "$file"
  else
    echo "not in HOME any more: $file"
  fi
done
git status --short
