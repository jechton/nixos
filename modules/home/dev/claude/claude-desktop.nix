# Claude pieces that only make sense on the desktop hosts: the GUI app, voice
# input, a browser for impeccable, and impermanence paths. The shared Claude
# Code config is in claude.nix. The system side (keyring env var) is in
# modules/system/claude-desktop.nix.
{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    # Design plugin. Needs a browser, so it stays off the headless Pi.
    programs.claude-code.plugins.impeccable = "${inputs.impeccable}/plugin";

    home.packages = [
      # keep-sorted start
      inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop
      # impeccable's URL scanning only auto-detects Chrome, Chromium, Edge and Brave.
      pkgs.chromium
      pkgs.sox
      # keep-sorted end
    ];

    home.persistence."/persist" = {
      directories = [
        ".claude"
        ".claude-work"
        ".config/Claude" # Claude Desktop login session and app state
        "Claude" # Claude Desktop artifacts and scheduled tasks
      ];
      files = [ ".claude.json" ];
    };
  };
}
