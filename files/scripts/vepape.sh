#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p gum wlr-randr gnugrep gawk mpvpaper mpv ffmpeg socat

set -euo pipefail

usage() {
    cat >&2 <<'EOF'
Usage:
  voo [fill|none] [directory]

If no directory is provided, you will be prompted for one.
Select one or more video files with gum.

While a video is playing:
  - All key presses are forwarded to mpv (via IPC)
  - Press ? at any time to immediately force-exit the script
EOF
}

# No arguments at all → show help and exit
if [[ $# -eq 0 ]]; then
    usage
    exit 0
fi

mode="none"
directory=""

# Accept the mode and directory in either order.
for arg in "$@"; do
    case "${arg,,}" in
        fill|filled|fullscreen|stretch|stretched|2)
            mode="fill"
            ;;
        none|original|1)
            mode="none"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ -n "$directory" ]]; then
                echo "Error: Unexpected extra argument: $arg" >&2
                usage
                exit 1
            fi
            directory="$arg"
            ;;
    esac
done

if [[ -z "$directory" ]]; then
    directory=$(gum input --placeholder "Directory containing videos")
fi

if [[ -z "$directory" ]]; then
    echo "Error: No directory provided." >&2
    exit 1
fi

# Allow either a directory or a single video file.
if [[ -f "$directory" ]]; then
    if [[ ! -r "$directory" ]]; then
        echo "Error: File is not readable: $directory" >&2
        exit 1
    fi
elif [[ ! -d "$directory" || ! -r "$directory" ]]; then
    echo "Error: Directory is missing, unreadable, or does not exist: $directory" >&2
    exit 1
fi

if ! command -v gum >/dev/null 2>&1; then
    echo "Error: gum is required. Install it and try again." >&2
    exit 1
fi

# Build a null-delimited list so filenames containing spaces are handled safely.
mapfile -d '' files < <(
    find "$directory" -maxdepth 1 -type f -readable -print0
)

if ((${#files[@]} == 0)); then
    echo "Error: No readable files found in: $directory" >&2
    exit 1
fi

# Map basenames → full paths. Always use basenames for the gum menu.
declare -A path_by_name=()
names=()

for file in "${files[@]}"; do
    name="${file##*/}"
    [[ -n "$name" ]] || continue
    names+=("$name")
    path_by_name["$name"]="$file"
done

if ((${#names[@]} == 0)); then
    echo "Error: No usable files found." >&2
    exit 1
fi

mapfile -t selected_names < <(
    printf '%s\n' "${names[@]}" | gum choose --no-limit \
        --header $'\033[1mChoose File(s)\033[0m\n\033[1mTab/Space: Select, Return: Confirm\033[0m'
)

if ((${#selected_names[@]} == 0)); then
    echo "No files selected." >&2
    exit 1
fi

display=$(
    wlr-randr |
        awk '
            /^[^[:space:]]/ { output = $1 }
            /Enabled: yes/ { print output; exit }
        '
)

if [[ -z "$display" ]]; then
    echo "Error: Could not find an enabled display." >&2
    exit 1
fi

mpv_options="no-audio loop"
if [[ "$mode" == "fill" ]]; then
    mpv_options+=" panscan=1"
fi

socket="/tmp/voo-mpv-$$.sock"
cleanup() {
    rm -f "$socket" 2>/dev/null || true
    # Best-effort kill of any leftover mpvpaper from this script
    pkill -P $$ mpvpaper 2>/dev/null || true
}
trap cleanup EXIT

for name in "${selected_names[@]}"; do
    video="${path_by_name[$name]}"

    if ! ffprobe -v error -select_streams v:0 \
         -show_entries stream=codec_type -of csv=p=0 "$video" 2>/dev/null |
            grep -q '^video$'; then
        echo "Skipping non-video file: $video" >&2
        continue
    fi

    echo "Playing: $video"
    echo "Press ? to force-exit. Other keys are forwarded to mpv."

    rm -f "$socket" 2>/dev/null || true

    # Start mpvpaper in background with IPC socket
    mpvpaper -v -s -a "$display" \
             --mpv-options "$mpv_options input-ipc-server=$socket" \
             "$video" &
    mpv_pid=$!

    # Wait briefly for the socket to appear
    for _ in {1..30}; do
        [[ -S "$socket" ]] && break
        sleep 0.1
    done

    if [[ ! -S "$socket" ]]; then
        echo "Warning: IPC socket did not appear; key forwarding disabled for this video." >&2
    fi

    # Listen for keys while the process is alive
    while kill -0 "$mpv_pid" 2>/dev/null; do
        if read -r -t 0.15 -n 1 -s key; then
            if [[ "$key" == "?" ]]; then
                echo
                echo "Force-exit requested (?)."
                # Kill the mpvpaper process group if possible, then the PID
                kill -- -"$mpv_pid" 2>/dev/null || kill "$mpv_pid" 2>/dev/null || true
                # Also try to stop any child mpv
                pkill -P "$mpv_pid" 2>/dev/null || true
                wait "$mpv_pid" 2>/dev/null || true
                exit 0
            fi

            # Forward the key to mpv via IPC (if socket exists)
            if [[ -S "$socket" ]]; then
                printf '{ "command": ["keypress", "%s"] }\n' "$key" \
                    | socat - "$socket" >/dev/null 2>&1 || true
            fi
        fi
    done

    # Ensure it is reaped
    wait "$mpv_pid" 2>/dev/null || true
    rm -f "$socket" 2>/dev/null || true
done

echo "All selected videos finished."
