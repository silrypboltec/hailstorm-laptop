#!/usr/bin/env bash

arg=$1
if [[ -n "$arg" ]]; then
    echo "No Directory Provided"
    exit 1
fi

(cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | awk '{print $1}')
