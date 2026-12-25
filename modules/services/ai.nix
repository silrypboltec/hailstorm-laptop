{ config, pkgs, lib, inputs, ... }:
{
  services.ollama = {
    enable = true;
    host = "127.0.0.1";
    port = 11434;
    group = "ollama";
    # home = "/mnt/windows/Users/glenda/ollama";
    models = "/mnt/windows/Users/glenda/ollama/models";
    environmentVariables = {
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_MODELS = "/mnt/windows/Users/glenda/ollama/models"; # Model Directory (Env. Variable)
    };
    package = pkgs.unstable.ollama-cpu;
  };
  systemd.services = {
    ollama = {
      serviceConfig = {
        ReadWritePaths = [
          "/mnt/windows/Users/glenda/ollama"
        ];
      };
      unitConfig = {
        RequiresMountsFor = [
          "/mnt/windows/Users/glenda/ollama"
        ];
      };
    };    
  };
}
