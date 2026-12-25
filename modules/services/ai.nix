{ config, pkgs, lib, inputs, ... }:
{
  services.ollama = {
    enable = true;
    host = "127.0.0.1";
    port = 11434;
    group = "ollama";
    home = "/mnt/windows/Users/glenda/ollama";
    models = "/mnt/windows/Users/glenda/ollama/models"; # Model Directory
    environmentVariables = {
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_MODELS = "/mnt/windows/Users/glenda/ollama/models"; # Model Directory (Env. Variable)
    };
    package = pkgs.unstable.ollama-cpu; # As opposed to 'pkgs.ollama-cuda'.
  };
  systemd.services = {
    ollama = {
      unitConfig = {
        RequiresMountsFor = [
          "/mnt/windows/Users/glenda/ollama"
        ];
      };
    };    
  };
}
