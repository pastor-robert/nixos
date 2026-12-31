{
  config,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    ollama
    open-webui
    (llm.withPlugins {
      llm-git = true;
      llm-ollama = true;
      llm-gemini = true;
      llm-cmd = true;
    })
  ];

  systemd.user.services = {
    ollama = {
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

    open-webui = {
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
  };

  programs = {
    claude-code = {
      enable = true;

      settings = {
        model = "beam:cloud";

        env = {
          # Point Claude Code to your local or remote Ollama server
          ANTHROPIC_BASE_URL = "http://127.0.0.1:11434/";
          ANTHROPIC_AUTH_TOKEN = "ollama";
          ANTHROPIC_API_KEY = "";

          # Map internal tier aliases (haiku/sonnet/opus) and subagents to your local model
          ANTHROPIC_DEFAULT_OPUS_MODEL = "beam:cloud";
          ANTHROPIC_DEFAULT_SONNET_MODEL = "beam:cloud";
          ANTHROPIC_DEFAULT_HAIKU_MODEL = "beam:cloud";
          CLAUDE_CODE_SUBAGENT_MODEL = "beam:cloud";

          # Tell Claude Code your Ollama context window size (32k–64k+ recommended)
          CLAUDE_CODE_MAX_CONTEXT_TOKENS = "200000";

          # Disable Anthropic telemetry and attribution headers that break local KV caching
          CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
          CLAUDE_CODE_ATTRIBUTION_HEADER = "0";
        };
      };
    };

    opencode = {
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
              "beam:cloud" = {
                name = "beam:cloud";
              };
              "mistral-large-4:cloud" = {
                name = "mistral-large-4:cloud";
              };
            };
          };
        };
        permissions = [
          # Keep your existing broad shell rules first, then add deny exceptions at the bottom:
          {
            action = "shell";
            resource = "find /*";
            effect = "deny";
          }
          {
            action = "shell";
            resource = "find /nix/*";
            effect = "deny";
          }
        ];
        policies = [
          {
            action = "tool.use";
            resource = "shell:find /*";
            effect = "deny";
          }
          {
            action = "tool.use";
            resource = "shell:find /nix/*";
            effect = "deny";
          }
        ];
      };
    };
  };
}
