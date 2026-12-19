#!/usr/bin/env bash

prompt=$@
providers=("qai" "powerbrain" "koboldai")
imageProviders=("pollinations")

for provider in "${providers[@]}"; do
    echo "Trying Provider: '$provider'..."
    output=$(tgpt --provider "$provider" "$prompt" 2>&1)
    status=$?
    if [ $status -eq 0 ]; then
        echo "$output"
        exit 0
    else
        echo "Provider: '$provider' failed."
    fi
done
echo "All Providers failed."
exit 1
