{
  lib,
  config,
  pkgs,
  ...
}:
let
  # shortcut: beta AppImage until a 3.x release lands in nixpkgs. Then swap back to pkgs.heroic.
  heroic-beta =
    let
      pname = "heroic";
      version = "3.0.0-beta.2";
      src = pkgs.fetchurl {
        url = "https://github.com/Heroic-Games-Launcher/HeroicGamesLauncher/releases/download/v${version}/Heroic-${version}-linux-x86_64.AppImage";
        hash = "sha256-sZtCKLOTWB2mPWFhtEif2FBYv1E4rNbTOq+sgGkWZXI=";
      };
      contents = pkgs.appimageTools.extract { inherit pname version src; };
    in
    pkgs.appimageTools.wrapType2 {
      inherit pname version src;
      extraInstallCommands = ''
        install -Dm444 ${contents}/heroic.desktop -t $out/share/applications
        substituteInPlace $out/share/applications/heroic.desktop --replace-fail 'Exec=AppRun' 'Exec=heroic'
        cp -r ${contents}/usr/share/icons $out/share
      '';
    };
in
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    programs.prismlauncher.enable = true;

    home.packages = with pkgs; [
      # keep-sorted start
      (bottles.override { removeWarningPopup = true; })
      heroic-beta
      itch
      osu-lazer-bin
      # keep-sorted end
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
