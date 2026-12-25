#!/usr/bin/env bash

printf "Continue renaming \033[1mALL\033[0m files in this directory into their <hash>.<ext>? [y/n]: "
read -r continue

if [[ "$continue" != [yY] ]]; then
    echo "Aborting..."
    exit 1
fi

for f in *; do
  [ -f "$f" ] || continue
  hash=$(sha256sum -- "$f" | awk '{print $1}')
  ext="${f##*.}"
  [[ "$f" == *.* ]] && ext=".$ext" || ext=""
  mv -n -- "$f" "${hash}${ext}"
done
