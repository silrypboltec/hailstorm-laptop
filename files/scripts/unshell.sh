#!/usr/bin/env bash

packages=()
for package in "$@"; do
  packages+=("github:NixOS/nixpkgs/nixos-unstable#$package")
done

exec nix shell "${packages[@]}"
