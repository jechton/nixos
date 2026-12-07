{
  lib,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    programs.prismlauncher.enable = true;

    home.packages = with pkgs; [
      # keep-sorted start
      (bottles.override { removeWarningPopup = true; })
      heroic
      itch
      osu-lazer-bin
      # keep-sorted end
    ];

    services.ludusavi = {
      enable = true;
      settings = {
        # Replaces the default, so add the manifest back
        manifest.url = "https://raw.githubusercontent.com/mtkennerly/ludusavi-manifest/master/data/manifest.yaml";
        backup.path = "~/Games/Ludusavi";
        restore.path = "~/Games/Ludusavi";
        roots = [
          {
            path = "~/.local/share/Steam";
            store = "steam";
          }
          {
            path = "~/.config/heroic";
            store = "heroic";
          }
          {
            path = "~/.local/share/bottles/bottles/Gaming";
            store = "otherWine";
          }
        ];
      };
    };

    home.persistence."/persist".directories = [
      # keep-sorted start
      ".config/heroic"
      ".config/itch"
      ".config/millennium"
      ".local/share/Steam"
      ".local/share/bottles"
      ".local/share/osu"
      # Timer run records, so a missed Ludusavi backup runs after boot
      ".local/share/systemd/timers"
      ".renpy"
      ".steam"
      # keep-sorted end
    ];
  };
}
