# Standalone home-manager config for the Raspberry Pi (bunpi), which runs
# Debian with the Nix package manager, not NixOS. Only the shared shell,
# editor, mise and Claude modules are imported: the rest of modules/home is
# desktop software (niri, GUI apps) or reads the system config through osConfig.
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./dup.nix
    ./stubs.nix
    inputs.stylix.homeModules.stylix
    ../../modules/home/cli/fish.nix
    ../../modules/home/cli/shell.nix
    ../../modules/home/dev/claude/claude.nix
    (inputs.import-tree ../../modules/home/dev/helix)
    (inputs.import-tree ../../modules/home/dev/neovim)
    ../../modules/home/dev/mise.nix
  ];

  # No Wayland over SSH: copy through the terminal (OSC 52) instead of the
  # desktop clipboard the neovim module selects.
  programs.helix.settings.editor.clipboard-provider = lib.mkForce "termcode";
  programs.nvf.settings.vim = {
    clipboard.providers.wl-copy.enable = lib.mkForce false;
    luaConfigRC.osc52 = ''
      local osc52 = require("vim.ui.clipboard.osc52")
      vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        -- Terminals rarely answer paste queries, so paste from the register.
        paste = {
          ["+"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
          ["*"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
        },
      }
    '';
  };

  home = {
    username = "jeremiah";
    homeDirectory = "/home/jeremiah";
    stateVersion = "26.11";
    # Tools like uv and claude install here.
    sessionPath = [ "/home/jeremiah/.local/bin" ];
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      # Keep the current generation plus one rollback, same as the laptop.
      extraArgs = "--keep-one";
    };
  };

  # Docker comes from Debian. Dangling images only is not enough: `dup` leaves
  # the old tagged images behind, so drop unused images older than a week.
  # Volumes are left alone.
  systemd.user = {
    # User units get a minimal PATH, and nh clean shells out to `nix`.
    services.nh-clean.Service.Environment = [
      "PATH=%h/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/usr/bin:/bin"
    ];
    services.docker-prune = {
      Unit.Description = "Remove unused Docker images older than a week";
      Service = {
        Type = "oneshot";
        ExecStart = "/usr/bin/docker image prune -a -f --filter until=168h";
      };
    };
    timers.docker-prune = {
      Unit.Description = "Weekly Docker image prune";
      Timer = {
        OnCalendar = "weekly";
        Persistent = true;
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };

  # Update the Pi from the pushed flake, showing a diff of what changed.
  # --refresh skips the 1 hour flake cache so a fresh push is picked up.
  # accept-flake-config trusts the flake's extra binary caches, which the
  # Pi's Nix ignores otherwise.
  programs.fish.shellAliases.hms = "nh home switch github:jechton/nixos -c pi -b bak -d always -- --refresh --option accept-flake-config true";

  # Terminal-only stylix: no GUI targets. Same scheme as the laptop.
  stylix = {
    enable = true;
    autoEnable = false;
    enableReleaseChecks = false;
    polarity = "dark";
    base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/gruvbox-material-dark-medium.yaml";
    targets = {
      bat.enable = true;
      fish.enable = true;
      fzf.enable = true;
      helix.enable = true;
      nvf.enable = true;
      starship.enable = true;
      vivid.enable = true;
    };
  };

  # shell.nix builds nix-direnv against this; standalone home-manager leaves
  # it unset. Same Nix implementation as the desktop hosts (modules/system/nixos.nix).
  nix.package = pkgs.lixPackageSets.stable.lix;

  # Hide the "unread news items" notice after each switch.
  news.display = "silent";

  programs.home-manager.enable = true;
}
