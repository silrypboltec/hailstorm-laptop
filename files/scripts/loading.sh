#!/usr/bin/env bash

# Use 'loadingSpinner "Loading something..."' to invoke Spinner.
loadingSpinner() {
  local text="${@:-Loading...}"
  frames=(
    "⠇⠀" "⠏⠀" "⠋⠀" "⠋⠁"
    "⠉⠁"
    "⠈⠙" "⠀⠹" "⠀⠸"
    "⠀⠼" "⠀⠴" "⠠⠴"
    "⠤⠄"
    "⠦⠀" "⠧⠀"
  )

  tput civis
  trap 'tput cnorm; echo ""; exit' INT TERM EXIT

  while true; do
    for frame in "${frames[@]}"; do
      printf "\r%s %s" "$frame" "$text"
      sleep 0.025
    done
  done
}
