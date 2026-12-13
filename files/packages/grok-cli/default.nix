
{ pkgs ? import <nixpkgs> {} }:
pkgs.buildNpmPackage rec {
  pname = "grok-cli";
  version = "0.0.33";

  src = pkgs.fetchFromGitHub {
    owner = "superagent-ai";
    repo = "grok-cli";
    tag = "@vibe-kit/grok-cli@${version}";
    hash = "sha256-4+be/H/LEMNxNTYHW7L4wDIKPm09yuYo4r08ZeBiJ4w=";
  };

  npmDepsHash = "sha256-Yl51fCnI3soQ4sGBg4dr+kVak8zYEkMTgyUKDaRK6N0=";

  nativeBuildInputs = [ pkgs.nodejs_latest ];

  passthru.tests = {
    help-command = pkgs.runCommand "grok-help-test" { } ''
      output="$(${pkgs.self.grok-cli}/bin/grok --help)"
      echo "$output" > $out

      echo "$output" | grep -Eq "Usage: grok.+"
    '';
  };

  meta = {
    description = "AI agent CLI powered by Grok";
    homepage = "https://github.com/superagent-ai/grok-cli";
    license = pkgs.lib.licenses.mit;
    maintainers = with pkgs.lib.maintainers; [
      silrypboltec
    ];
    mainProgram = "grok";
    platforms = pkgs.lib.platforms.all;
  };
}
