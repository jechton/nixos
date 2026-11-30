{ pkgs, ... }:
let
  # Spell file named "programming", built from the cspell word lists.
  programmingWords = pkgs.runCommandLocal "nvim-spell-programming" { } ''
    cd ${pkgs.cspell}/lib/node_modules/cspell/node_modules/@cspell
    # mkspell takes single words: drop comments, phrases and affix markers.
    # Each word is added in lowercase too: "SHA256" alone rejects "sha256".
    for dict in bash css docker filetypes git html lua node npm python shell software-terms typescript; do
      find "dict-$dict" -name '*.txt' -exec cat {} +
      find "dict-$dict" -name '*.txt.gz' -exec zcat {} +
    done | grep -E '^[A-Za-z][A-Za-z0-9]*$' | sed 'p;s/.*/\L&/' | sort -u > "$TMPDIR/words"
    mkdir -p $out/spell
    ${pkgs.neovim-unwrapped}/bin/nvim --headless --clean \
      -c "mkspell $out/spell/programming $TMPDIR/words" -c 'qa!'
    test -s $out/spell/programming.utf-8.spl
  '';
in
{
  programs.nvf.settings.vim = {
    spellcheck = {
      enable = true;
      # Generated or name-only files. toggleterm is the nvf default.
      ignoredFiletypes = [
        "gitignore"
        "gomod"
        "gosum"
        "toggleterm"
      ];
      languages = [
        "en"
        "programming"
      ];
      extraSpellWords."en.utf-8" = [
        # keep-sorted start
        "NVMe"
        "NetworkManager"
        "NixOS"
        "archlinux"
        "autologin"
        "automounts"
        "btrfs"
        "cachyos"
        "catppuccin"
        "dconf"
        "deadnix"
        "devenv"
        "devshell"
        "direnv"
        "dmenu"
        "entr"
        "envfs"
        "evdev"
        "flakehub"
        "forgejo"
        "gamescope"
        "gdbus"
        "ghostty"
        "gitsigns"
        "gpg"
        "gpu"
        "greetd"
        "gtk"
        "gutenprint"
        "kdeconnect"
        "kdl"
        "keybind"
        "keybinds"
        "landlock"
        "lazydocker"
        "libsecret"
        "llm"
        "lockdown"
        "luks"
        "lvm"
        "mimeapps"
        "mise"
        "mkswapfile"
        "mnt"
        "mpv"
        "nixd"
        "nixfmt"
        "nixos"
        "nixpkgs"
        "nmcli"
        "noice"
        "nvf"
        "oom"
        "pam"
        "pipewire"
        "pkgs"
        "plymouth"
        "popups"
        "qimgv"
        "readahead"
        "rnnoise"
        "rofi"
        "scsi"
        "shiftwidth"
        "speechd"
        "statix"
        "subvol"
        "subvolume"
        "swapfile"
        "swappy"
        "tmpfiles"
        "tmpfs"
        "treefmt"
        "udiskie"
        "uids"
        "upower"
        "usb"
        "wifi"
        "wikilink"
        "wireplumber"
        "writeback"
        "xdg"
        "xwayland"
        "zathura"
        "zigbee"
        "zstd"
        "zswap"
        # keep-sorted end
      ];
    };
    additionalRuntimePaths = [ programmingWords.outPath ];
  };
}
