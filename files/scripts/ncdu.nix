{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  buildInputs = [
    pkgs.ncdu
  ];
  shellHook = ''
    ncdu
    exit
  '';
}
