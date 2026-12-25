#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p libinput

doas libinput list-devices \
    | awk -F': +' ' \
    BEGIN { print "DEVICE\tKERNEL\tID\tCAPABILITIES" } \
    /^Device:/ { dev=$2 } \
    /^Kernel:/ { kern=$2 } \
    /^Id:/ { id=$2 } \
    /^Capabilities:/ { print dev "\t" kern "\t" id "\t" $2 }' \
    | column -t -s $'\t'
