{
  config,
  pkgs,
  lib,
  ...
}:
let
  gdriveMountDir = "/home/rob/gdrive/MyDrive";
  gdriveSharedMountDir = "/home/rob/gdrive/SharedDrives";
in
{
  home = {
    username = "rob";
    homeDirectory = "/home/rob";
    stateVersion = "25.11";
  };

  home.packages = with pkgs; [
    ollama
    open-webui
    (llm.withPlugins {
      llm-git = true;
      llm-ollama = true;
      llm-gemini = true;
      llm-cmd = true;
    })
    pstree
  ];

  # Create mount point directories
  home.activation.createRcloneMountPoints = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${gdriveMountDir}"
    run mkdir -p "${gdriveSharedMountDir}"
  '';

  # Systemd user services for rclone mounts
  systemd.user.services = {
    drkonqi-coredump-pickup.unitConfig.ConditionPathExists = "/var/empty";
    rclone-gdrive = {
      Unit = {
        Description = "Mount Google Drive with rclone";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "simple";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${gdriveMountDir}";
        ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: ${gdriveMountDir} --vfs-cache-mode full --vfs-cache-max-age 72h --vfs-read-chunk-size 128M --vfs-read-chunk-size-limit off --buffer-size 128M --poll-interval 15s --dir-cache-time 72h --log-level INFO";
        ExecStop = "/run/wrappers/bin/fusermount -u ${gdriveMountDir}";
        Restart = "on-failure";
        RestartSec = "10s";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };

    rclone-gdrive-shared = {
      Unit = {
        Description = "Mount 'Shared with me' Google Drive files with rclone";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "simple";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${gdriveSharedMountDir}";
        ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: ${gdriveSharedMountDir} --drive-shared-with-me --vfs-cache-mode full --vfs-cache-max-age 72h --vfs-read-chunk-size 128M --vfs-read-chunk-size-limit off --buffer-size 128M --poll-interval 15s --dir-cache-time 72h --log-level INFO";
        ExecStop = "/run/wrappers/bin/fusermount -u ${gdriveSharedMountDir}";
        Restart = "on-failure";
        RestartSec = "10s";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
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

    git = {
      enable = true; # Generates ~/.config/git/config
      lfs.enable = true;

      settings = {
        user = {
          name = "Rob Adams";
          email = "rob@rob-adams.us";
        };
        init.defaultBranch = "main";
        push.autoSetupRemote = true;
        alias = {
          # co = "checkout";
          # ci = "commit";
          # s = "status";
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
