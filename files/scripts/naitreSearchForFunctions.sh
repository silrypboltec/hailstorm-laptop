#!/usr/bin/env bash

printf "Search Term: "
read -r search
strings $(which naitre) | grep -E "${search}"
