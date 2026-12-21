#!/usr/bin/env bash

:'
#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p bubblewrap
#!nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz
'

SANDBOX_HOME="$HOME/.private"
mkdir -p "$SANDBOX_HOME"

exec bwrap \
  --unshare-all \
  --share-net \
  --die-with-parent \
  --new-session \
  --proc /proc \
  --dev /dev \
  --dev-bind-try /dev/dri /dev/dri \
  --tmpfs /tmp \
  --tmpfs /run \
  --ro-bind /nix /nix \
  --ro-bind /run/current-system /run/current-system \
  --ro-bind-try /run/opengl-driver /run/opengl-driver \
  --ro-bind /etc/resolv.conf /etc/resolv.conf \
  --ro-bind /etc/hosts /etc/hosts \
  --ro-bind /etc/ssl /etc/ssl \
  --ro-bind /etc/fonts /etc/fonts \
  --ro-bind /etc/profiles/per-user/puppy /etc/profiles/per-user/puppy \
  --ro-bind-try /etc/static /etc/static \
  --dir "$XDG_RUNTIME_DIR" \
  --setenv NIXOS_OZONE_WL 1 \
  --ro-bind-try "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" \
  --ro-bind-try "$XDG_RUNTIME_DIR/pipewire-0" "$XDG_RUNTIME_DIR/pipewire-0" \
  --ro-bind-try "$XDG_RUNTIME_DIR/pulse" "$XDG_RUNTIME_DIR/pulse" \
  --bind "$SANDBOX_HOME" "$HOME" \
  --tmpfs "$HOME/.config/fish" \
  --dir "$HOME/.local/share/fish" \
  --dir "$HOME/.config/fish" \
  --ro-bind "$HOME/.config/fish/config.fish" "$HOME/.config/fish/config.fish" \
  --ro-bind-try "$HOME/.config/fish/functions" "$HOME/.config/fish/functions" \
  --ro-bind-try "$HOME/.config/fish/conf.d" "$HOME/.config/fish/conf.d" \
  --ro-bind-try "$HOME/.config/fish/completions" "$HOME/.config/fish/completions" \
  --ro-bind /etc/passwd /etc/passwd \
  --ro-bind /etc/group /etc/group \
  --setenv DBUS_SESSION_BUS_ADDRESS /dev/null \
  alacritty \
    --config-file "$HOME/.config/alacritty/private.toml" \
    --title private \
    --class private \
    -e torsocks fish --private
