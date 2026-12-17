# Source Scripts and Functions
if [ -d "$HOME/.scripts/shell" ]; then
  for script in "$HOME/.scripts/shell"/*; do
    [ -f "$script" ] && source "$script"
  done
fi

# c d-Directory Function
function c() {
  if [[ $1 == d* ]]; then
    local target="${1#d}"
    builtin cd "$target"
  else
    echo "Usage: c d<directory>"
  fi
}

# Echo Out File
echoout() {
  echo "$(<"$1")"
}

# Nix and Home Generations
nixgens() {
  NixGens=$(doas nix-env --list-generations --profile /nix/var/nix/profiles/system)
  HomeGens=$(home-manager generations)
  echo -e "NixOS Generations:\n$NixGens\nHome-Manager Generations:\n$HomeGens\n"
}

# Nix Clean
clean() {
  doas nix-store --gc
  doas nix-collect-garbage -d
  nix store optimise
}

# Ports
ports() {
  doas ss -tulnp | awk '
    NR==1 {print; next}
    {printf "%-5s %-20s %-30s %-30s %s\n", $1, $5, $6, $7, $9}'
}

# File Edit Picker
edit() {
  local file
  file=$(fzf) || return
  emacs -nw "$file"
}

# Translate Text to English
translate() {
  trans -brief :"en" "$@"
}

# Progress Bar Move
move() {
  command mv "$@" &
  pid=$!
  progress -mp $pid
  wait $pid
}

# Trash
trash() {
  local file="$1"
  local dir="$HOME/.local/share/Trash/files"
  mkdir -p "$dir"
  mv "$file" "$dir"
  echo "Moved $file to Trash."
}

# Serve HTTP Server in Current Directory
serve() {
  local port
  if [ -z "$1" ]; then
    port=8000
  else
    port="$1"
  fi
  nix-shell -p python3 --run "python3 -m http.server "$port""
}

# Backup Files
backup() {
  if [ -z "$1" ]; then
    echo "Usage: backup <File>"
    return 1
  fi
  cp -r "$1" "$1.$(date +%Y%m%d_%H%M%S).backup"
}

touch() {
  command touch "$@"
  for arg in "$@"; do
    if [[ "$arg" == *.sh && -f "$arg" ]]; then
      chmod a+x -- "$arg"
    fi
  done
}

ec() {
  command guix shell emacs-pgtk -- emacsclient -c -nw "$@"
  for arg in "$@"; do
    if [[ "$arg" == *.sh && -f "$arg" ]]; then
      chmod a+x -- "$arg"
    fi
  done
}

# Guix Initialization and Setup
GUIX_PROFILE="$HOME/.config/guix/current"
. "$GUIX_PROFILE/etc/profile"
GUIX_PROFILE="$HOME/.guix-profile"
. "$GUIX_PROFILE/etc/profile"
GUIX_PROFILE="/var/guix/profiles/per-user/puppy/guix-profile"
. "$GUIX_PROFILE/etc/profile"
source "$GUIX_PROFILE/etc/profile"

# Initialize Zoxide (cd alternative).
eval "$(zoxide init zsh)"

# Remove Aliases
unalias -m 9
unalias -m grep

eval "$(direnv hook zsh)"
