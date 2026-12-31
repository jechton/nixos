{
  lib,
  config,
  pkgs,
  ...
}:
let
  apdoomBin = lib.getExe (
    pkgs.appimageTools.wrapType2 {
      pname = "apdoom";
      version = "2.0.0";
      src = pkgs.fetchurl {
        url = "https://github.com/ArchipelagoDoom/APDoom/releases/download/v2.0.0/APDoom-2.0-Linux-x86_64.AppImage";
        hash = "sha256-NuYzY61kPDxMk9NdFV6/t+DdEFLjXiZak3yuSTxjeio=";
      };
    }
  );
in
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    programs.prismlauncher.enable = true;

    home.packages = with pkgs; [
      # keep-sorted start
      (bottles.override { removeWarningPopup = true; })
      archipelago
      heroic
      itch
      osu-lazer-bin
      # keep-sorted end

      # APDoom writes saves to ./save, so run it from the synced Games folder
      (writeShellScriptBin "apdoom" ''
        mkdir -p ~/Games/apdoom && cd ~/Games/apdoom || exit 1
        exec ${apdoomBin} \
          -iwad ~/.local/share/Steam/steamapps/common/"Ultimate Doom"/base/DOOM.WAD "$@"
      '')
    ];

    services.ludusavi = {
      enable = true;
      settings = {
        # Replaces the default, so add the manifest back
        manifest.url = "https://raw.githubusercontent.com/mtkennerly/ludusavi-manifest/master/data/manifest.yaml";
        theme = "dark";
        # Nix manages the version
        release.check = false;
        backup = {
          path = "~/Games/Ludusavi";
          format = {
            chosen = "zip";
            zip.compression = "zstd";
          };
          # Keep older copies so a corrupt save can't overwrite the only good one.
          # Differentials store only changed files.
          retention = {
            full = 2;
            differential = 6;
          };
          filter.excludeStoreScreenshots = true;
        };
        restore.path = "~/Games/Ludusavi";
        # Not in the manifest. Saves live where the apdoom wrapper runs.
        customGames = [
          {
            name = "APDoom";
            files = [ "~/Games/apdoom/save" ];
          }
        ];
        # Backups synced from the desktop use its paths. Restore-only, so local backups keep real paths.
        redirects = [
          {
            kind = "restore";
            source = "/var/home/jeremiah";
            target = config.home.homeDirectory;
          }
          {
            kind = "restore";
            source = "/var/mnt/honey/Bottles";
            target = "${config.home.homeDirectory}/.local/share/bottles/bottles";
          }
        ];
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
      ".local/share/Archipelago"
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
