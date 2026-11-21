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
    inputs.stylix.homeModules.stylix
    ../../modules/home/cli/fish.nix
    ../../modules/home/cli/shell.nix
    ../../modules/home/dev/claude/claude.nix
    ../../modules/home/dev/helix.nix
    ../../modules/home/dev/markup.nix
    ../../modules/home/dev/mise.nix
    ../../modules/home/dev/nix.nix
  ];

  # Options the shared modules read or set. The Pi has no impermanence and no
  # burrow profiles, so declare them as inert: persistence lists are accepted
  # and ignored, and the vm profile is always off.
  options = {
    burrow.profiles.vm.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      readOnly = true;
    };
    home.persistence = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            directories = lib.mkOption {
              type = lib.types.listOf lib.types.raw;
              default = [ ];
            };
            files = lib.mkOption {
              type = lib.types.listOf lib.types.raw;
              default = [ ];
            };
          };
        }
      );
      default = { };
    };
  };

  # No Wayland over SSH: copy through the terminal (OSC 52) instead of the
  # desktop clipboard helix.nix selects.
  programs.helix.settings.editor.clipboard-provider = lib.mkForce "termcode";

  home = {
    username = "jeremiah";
    homeDirectory = "/home/jeremiah";
    stateVersion = "26.11";
    # Tools like uv and claude install here.
    sessionPath = [ "/home/jeremiah/.local/bin" ];
  };

  # Update the Pi from the pushed flake. --refresh skips the 1 hour flake cache
  # so a fresh push is picked up. accept-flake-config trusts the flake's extra
  # binary caches, which the Pi's Nix ignores otherwise.
  programs.fish.shellAliases.hms = "home-manager switch --flake github:jechton/nixos#pi -b bak --refresh --option accept-flake-config true";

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
      starship.enable = true;
    };
  };

  # shell.nix builds nix-direnv against this; standalone home-manager leaves
  # it unset. Same Nix implementation as the desktop hosts (modules/system/nixos.nix).
  nix.package = pkgs.lixPackageSets.stable.lix;

  programs.home-manager.enable = true;
}
