# CLI tools and settings. Shared by the desktop hosts and the standalone Pi
# config (home/pi). The desktop-only parts are in shell-desktop.nix.
{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) getExe;
in
{
  home.packages = [
    # keep-sorted start
    pkgs.fastfetch
    pkgs.file
    pkgs.glow
    pkgs.gping
    pkgs.just
    pkgs.ookla-speedtest
    pkgs.pnpm
    pkgs.procs
    pkgs.trash-cli
    # keep-sorted end

    # Nix tools
    # keep-sorted start
    pkgs.nix-diff
    pkgs.nix-init
    pkgs.nix-tree
    pkgs.nurl
    # keep-sorted end
  ];

  programs = {
    fish.shellAbbrs.ns = "tv nix";

    # keep-sorted start block=yes newline_separated=yes
    aria2 = {
      enable = true;
      settings = {
        continue = true;
        max-connection-per-server = 16;
        split = 16;
        min-split-size = "1M";
        file-allocation = "falloc";
        disk-cache = "64M";
        # wait between retries instead of burning all tries at once
        retry-wait = 5;
        # keep the server's file date
        remote-time = true;
        # stop torrents once downloaded instead of seeding to ratio 1.0
        seed-time = 0;
        # no status block every 60s, the progress line is enough
        summary-interval = 0;
      };
    };

    btop = {
      enable = true;
      settings = {
        theme_background = false;
        disks_filter = "exclude=/nix/store";
      };
    };

    direnv = {
      enable = true;
      silent = true;

      nix-direnv = {
        enable = true;
        package = pkgs.nix-direnv.override { nix = config.nix.package; };
      };

      config = {
        global = {
          load_dotenv = true;
          hide_env_diff = true;
          warn_timeout = "1m";
        };
      };

      # store direnv layouts in cache instead of scattering .direnv/ in project dirs
      # https://github.com/direnv/direnv/wiki/Customizing-cache-location#hashed-directories
      stdlib = ''
        : ''${XDG_CACHE_HOME:=$HOME/.cache}
        declare -A direnv_layout_dirs

        direnv_layout_dir() {
          echo "''${direnv_layout_dirs[$PWD]:=$(
            echo -n "$XDG_CACHE_HOME"/direnv/layouts/
            echo -n "$PWD" | sha1sum | cut -d ' ' -f 1
          )}"
        }
      '';
    };

    nix-search-tv.enable = true;

    television.channels.nix-search-tv.metadata.name = lib.mkForce "nix";

    vivid.enable = true;
    # keep-sorted end
  };

  # Extra batpipe viewers for file types bat would show as plain text or raw
  # bytes. Matching is by lowercased file name; $1 is the file in each command.
  # lazy: extension globs only, no content sniffing. Upgrade path: test
  # `file --mime-type` in the supports function.
  xdg.configFile."batpipe/viewers.d/viewers.sh".text =
    let
      viewers = [
        {
          name = "glow";
          globs = [ "*.md" ];
          cmd = ''CLICOLOR_FORCE=1 ${getExe pkgs.glow} -- "$1"'';
        }
        {
          name = "pdf";
          globs = [ "*.pdf" ];
          cmd = ''${lib.getExe' pkgs.poppler-utils "pdftotext"} -layout -- "$1" -'';
        }
        {
          name = "image";
          globs = [
            "*.avif"
            "*.bmp"
            "*.gif"
            "*.jpeg"
            "*.jpg"
            "*.png"
            "*.tiff"
            "*.webp"
          ];
          cmd = ''
            ${getExe pkgs.chafa} -- "$1"
            ${getExe pkgs.exiftool} -- "$1"
          '';
        }
        {
          name = "json";
          globs = [ "*.json" ];
          cmd = ''${getExe pkgs.jq} -C . "$1"'';
        }
        {
          name = "media";
          globs = [
            "*.flac"
            "*.m4a"
            "*.mkv"
            "*.mov"
            "*.mp3"
            "*.mp4"
            "*.ogg"
            "*.opus"
            "*.wav"
            "*.webm"
          ];
          cmd = ''${lib.getExe' pkgs.ffmpeg "ffprobe"} -hide_banner -- "$1" 2>&1'';
        }
        {
          name = "archive";
          globs = [
            "*.7z"
            "*.rar"
            "*.tar.zst"
            "*.tzst"
          ];
          cmd = ''${lib.getExe' pkgs.libarchive "bsdtar"} -tvf "$1"'';
        }
        {
          name = "sqlite";
          globs = [
            "*.db"
            "*.sqlite"
            "*.sqlite3"
          ];
          cmd = ''${getExe pkgs.sqlite} "$1" .schema'';
        }
        {
          name = "csv";
          globs = [ "*.csv" ];
          cmd = ''${lib.getExe' pkgs.csvkit "csvlook"} --no-inference "$1"'';
        }
        {
          name = "tsv";
          globs = [ "*.tsv" ];
          cmd = ''${lib.getExe' pkgs.csvkit "csvlook"} --no-inference --tabs "$1"'';
        }
        {
          name = "document";
          globs = [
            "*.docx"
            "*.epub"
            "*.odt"
          ];
          cmd = ''${getExe pkgs.pandoc} -t plain -- "$1"'';
        }
        {
          name = "hex";
          globs = [
            "*.bin"
            "*.dll"
            "*.elf"
            "*.exe"
            "*.o"
            "*.so"
          ];
          cmd = ''${getExe pkgs.hexyl} -n 4KiB -- "$1"'';
        }
      ];
      mkViewer = v: ''
        BATPIPE_VIEWERS+=("${v.name}")

        viewer_${v.name}_supports() {
          case "''${1,,}" in
            ${lib.concatStringsSep "|" v.globs}) return 0 ;;
          esac
          return 1
        }

        viewer_${v.name}_process() {
          ${v.cmd}
        }

      '';
    in
    lib.concatMapStrings mkViewer viewers;

  home.persistence."/persist".directories = [
    ".cache/direnv"
    ".cache/nix"
    ".cache/tealdeer"
    ".local/share/direnv"
    ".local/share/fish"
    ".local/share/superfile"
    ".local/share/zoxide"
    ".local/state/superfile"
  ];
}
