#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p bubblewrap
#!nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz

SANDBOX_HOME="$HOME/.sandbox/discord"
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
  --setenv DBUS_SESSION_BUS_ADDRESS /dev/null \
  discord # --enable-features=UseOzonePlatform --ozone-platform=wayland
