# ai.nix -- put ai tools, llms, etc here
{ config, pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.llm.withPlugins {
      llm-git = true;
      llm-ollama = true;
      llm-gemini = true;
      llm-cmd = true;
    })
  ];
  services = {
    ollama.enable = true;
    open-webui = {
      enable = true;
      environment = {
        OLLAMA_BASE_URL="http://127.0.0.1:11434";
        WEBUI_AUTH="False";
      };
    };
  };
}
