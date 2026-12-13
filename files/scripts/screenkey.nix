{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  buildInputs = with pkgs; [
    screenkey
  ];
  shellHook = ''
    clear;echo "Starting Screenkey"
    screenkey --font "DejaVu Sans Mono" -t 0.65 --vis-shift
    clear;echo "Quitting Screenkey"
    exit
  '';
}
