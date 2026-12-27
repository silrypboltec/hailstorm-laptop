#!/usr/bin/env bash

export COLORTERM=truecolor
export TERMLINES=$(( $(tput cols) / $(tput lines) * 2 ))

if ! ollama_output=$(ollama ls 2>/dev/null); then
    echo -e "\e[1;31mError:\e[0m Ollama is not running."
    echo -e "Start it with \e[1mollama serve\e[0m or open the Ollama app and try again."
    exit 1
fi
models=$(echo "$ollama_output" | awk 'NR!=1 {print $1}')
if [[ -z "$models" ]]; then
    echo -e "\e[1;33mWarning:\e[0m No local Ollama models found."
    echo -e "Pull one first using: \e[1mollama pull llama3.2\e[0m"
    exit 1
fi

cleanup() {
    printf "\033]111\007\033[0m\033[H\033[2J" >/dev/tty
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '\033]11;rgb:13/14/0d\007\033[48;2;19;20;13m\033[H\033[2J' >/dev/tty


if [[ -f "$HOME/.duriosmodel" ]]; then
    DURIOSMODEL=$(<"$HOME/.duriosmodel")
    HEADER=$(echo -e " Choose ollama Model \n    Current Model    \n\e[1m${DURIOSMODEL}\e[0m\n")
    CURSORPREFIX=$(echo -e " 󱞩 ")
else
    HEADER="Choose a locally installed ollama Model:"
    CURSORPREFIX=" 󰁔 "
fi

selectedModel=$(ollama ls \
    | awk 'NR!=1 {print $1}' \
    | gum choose \
          --header "${HEADER}" \
          --header.foreground "#c3cd7c" \
          --header.background "#13140d" \
          --header.border "rounded" \
          --header.border-foreground "#c3cd7c" \
          --header.border-background "#13140d" \
          --height "${TERMLINES}" \
          --item.background "#13140d" \
          --item.foreground "#e5e3d6" \
          --selected.foreground "#13140d" \
          --selected.background "#c3cd7c" \
          --cursor "${CURSORPREFIX}" \
          --cursor.foreground "#13140d" \
          --cursor.background "#c3cd7c") || exit 130

[[ -z "${selectedModel}" ]] && exit 1

if gum confirm \
    --affirmative=" Yes" \
    --negative=" No" \
    --selected.foreground "#13140d" \
    --selected.background "#c3cd7c" \
    --unselected.foreground="#e5e3d6" \
    --unselected.background="#13140d" \
    --prompt.foreground="#c3cd7c" \
    --prompt.background="#13140d" \
    "Remember this Model for the Future?"; then
    echo "${selectedModel}" > "$HOME/.duriosmodel"
fi
