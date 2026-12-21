{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home.username = "rob";
  home.homeDirectory = "/home/rob";
  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    claude-code
    ollama
    open-webui
    (llm.withPlugins {
      llm-git = true;
      llm-ollama = true;
      llm-gemini = true;
      llm-cmd = true;
    })
  ];

  programs.git.enable = true;
  programs.opencode = {
    enable = true;
    settings = {
      model = "ollama/beam:cloud";
      autoupdate = false;
      provider = {
        ollama = {
          npm = "@ai-sdk/openai-compatible";
          name = "Ollama";
          options = {
            baseURL = "http://127.0.0.1:11434/v1";
          };
          models = {
            "beam:code" = {
              name = "beam:code";
            };
          };
        };
      };
    };
  };

  systemd.user.services.ollama = {
    Unit.Description = "Ollama Service";
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${config.home.homeDirectory}/.local/share/ollama/models";
      ExecStart = "${pkgs.ollama}/bin/ollama serve";
      Environment = [
        "OLLAMA_HOST=127.0.0.1:11434"
        "OLLAMA_MODELS=${config.home.homeDirectory}/.local/share/ollama/models"
      ];
      Restart = "on-failure";
      RestartSec = "3";
    };
    Install.WantedBy = [ "default.target" ];
  };

  systemd.user.services.open-webui = {
    Unit = {
      Description = "Open WebUI";
      After = [ "ollama.service" ];
      Wants = [ "ollama.service" ];
    };
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${config.home.homeDirectory}/.local/share/open-webui";
      ExecStart = "${pkgs.open-webui}/bin/open-webui serve --host 127.0.0.1 --port 8080";
      Environment = [
        "DATA_DIR=${config.home.homeDirectory}/.local/share/open-webui"
        "OLLAMA_BASE_URL=http://127.0.0.1:11434"
        "WEBUI_AUTH=False"
      ];
      Restart = "always";
      RestartSec = "3";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
