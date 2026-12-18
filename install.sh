#!/usr/bin/env bash
# Copy these dotfiles into $HOME. A file that would change is backed up first.
#
#   ./install.sh                 every package except services
#   ./install.sh hypr themes     only the named packages
#   ./install.sh -n              list what would change
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
backup=$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)
# services is opt-in: it starts a browser automation server.
packages=(hypr omarchy themes terminal cli shell bin)
dry_run=0

if [[ ${1:-} == -n ]]; then
  dry_run=1
  shift
fi
if (($#)); then
  packages=("$@")
fi

for package in "${packages[@]}"; do
  [[ -d $repo/$package ]] || { echo "no such package: $package" >&2; exit 1; }
  while IFS= read -r -d '' source; do
    path=${source#"$repo/$package/"}
    target=$HOME/$path
    cmp -s "$source" "$target" && continue
    echo "$path"
    ((dry_run)) && continue
    if [[ -e $target ]]; then
      mkdir -p "$backup/$(dirname "$path")"
      cp -a "$target" "$backup/$path"
    fi
    mkdir -p "$(dirname "$target")"
    cp -a --remove-destination "$source" "$target"
  done < <(find "$repo/$package" -type f -print0)
done
