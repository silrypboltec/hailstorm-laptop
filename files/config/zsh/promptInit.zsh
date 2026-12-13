if [[ -n "$IN_NIX_SHELL" ]]; then
  PROMPT='  nix-shell %~ '
else
  PROMPT='  %~ '
fi
if [[ -n "$GUIX_ENVIRONMENT" ]]; then
  PROMPT='  %~ '
fi
if [ -d "$HOME/.scripts/shell" ]; then
  for script in "$HOME/.scripts/shell"/*; do
    [ -f "$script" ] && source "$script"
  done
fi
