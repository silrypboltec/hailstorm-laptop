#!/usr/bin/env bash

files=()

for arg in "$@"; do
    if [[ -d "$arg" ]]; then
        while IFS= read -r -d '' f; do
            files+=("$f")
        done < <(find "$arg" -maxdepth 1 -type f -print0)
    elif [[ -f "$arg" ]]; then
        files+=("$arg")
    else
        printf 'Skipping: %s (not a file or directory)\n' "$arg" >&2
    fi
done

if ((${#files[@]} == 0)); then
    echo "Usage: preview IMAGE... | DIRECTORY..." >&2
    exit 1
fi

cols=$(tput cols 2>/dev/null || printf '%s' "${COLUMNS:-80}")
rows=$(tput lines 2>/dev/null || printf '%s' "${LINES:-24}")
(( rows > 1 )) && ((rows--))   # leave a row to avoid terminal scrolling
size="${cols}x${rows}"

common=(--align=vcenter --colors=full -p on)

if ((${#files[@]} == 1)); then
    chafa "${common[@]}" --label=off --size="$size" -- "${files[0]}"
else
    chafa "${common[@]}" --label=on --grid 6 -- "${files[@]}"
fi
