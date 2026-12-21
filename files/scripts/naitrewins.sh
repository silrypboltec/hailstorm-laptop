#!/usr/bin/env bash

json_data=$(hud-msg get all-clients)

mapfile -t my_array < <(echo "$json_data" \
                            | jq \
                                  -r '.clients[] | "\(.appid) \(.pid) \(.tags) \(.title)"')

for entry in "${my_array[@]}"; do
    echo "$entry" \
        | awk '{print "Name: " $1 "\n""PID: " $2"\n""Workspace: " $3"\n""Title: " $4"\n"}' \
        | sed 's/\[//g;s/\]//g'
done
