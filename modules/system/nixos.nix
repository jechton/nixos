{ lib, pkgs, ... }: {
  nixpkgs.config = {
    allowUnfree = true;
    allowBroken = false;
    allowUnsupportedSystem = false;
  };

  # /root is a read-only btrfs subvolume boundary after rollback; the nix
  # daemon needs a writable cache dir, so redirect it to the persisted /var/lib.
  systemd.services.nix-daemon.environment.XDG_CACHE_HOME = "/var/lib";

  # Cap daemon builds so a runaway build is throttled, then killed inside its
  # own cgroup, before the kernel OOM killer picks a victim system-wide.
  systemd.services.nix-daemon.serviceConfig = {
    MemoryHigh = "10G";
    MemoryMax = "12G";
  };

  # Background maintenance yields CPU and disk to interactive work.
  systemd.services.fstrim.serviceConfig = {
    Nice = 19;
    IOSchedulingClass = "idle";
  };
  systemd.services.nh-clean.serviceConfig = {
    Nice = 19;
    IOSchedulingClass = "idle";
  };

  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    channel.enable = false;
    settings = {
      accept-flake-config = true;

      experimental-features = [
        "nix-command"
        "flakes"
        "auto-allocate-uids"
        "cgroups"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];

      max-substitution-jobs = 128;
      http-connections = 128;

      # Build locally when a cache is down instead of failing, and give up on a
      # dead cache after 5s.
      fallback = true;
      connect-timeout = 5;

      max-jobs = 2;
      cores = 4;

      # Free up to 20GiB whenever there is less than 5GB left.
      # this setting is in bytes, so we multiply with 1024 by 3
      min-free = 5 * 1024 * 1024 * 1024;
      max-free = 20 * 1024 * 1024 * 1024;

      substituters = [
        # keep-sorted start
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://noctalia.cachix.org"
        # keep-sorted end
      ];

      trusted-public-keys = [
        # keep-sorted start
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        # keep-sorted end
      ];

      auto-optimise-store = true;
      warn-dirty = false;

      # for direnv GC roots
      keep-derivations = true;
      keep-outputs = true;

      # use xdg base directories for all the nix things
      use-xdg-base-directories = true;

      # defaults to false even with the experimental feature enabled; required
      # alongside auto-allocate-uids on lix
      # https://git.lix.systems/lix-project/lix/issues/1154
      use-cgroups = true;
      auto-allocate-uids = true;

      # avoid building on a tmpfs /tmp
      # https://github.com/NixOS/nixpkgs/issues/293114#issuecomment-2663470083
      build-dir = "/var/tmp";
    };

    # auto-optimise-store above dedupes on every build; this periodic pass
    # catches anything added before that was ever enabled
    optimise = {
      automatic = true;
      dates = [ "04:00" ];
    };
  };

  documentation = {
    enable = true;
    dev.enable = false;
    doc.enable = false;
    info.enable = false;
    man.enable = lib.mkDefault true;
    man.cache.enable = true;
    nixos.enable = false;
  };

  programs = {
    nh = {
      enable = true;
      clean = {
        enable = true;
        # Without this the weekly clean drops every direnv devshell root, so
        # large shell deps (chromium) are re-downloaded on next entry.
        extraArgs = "--keep-one";
      };
    };
    nix-ld.enable = true;
  };

  services.envfs.enable = true;

  # envfs disables the normal activation-script creation of /usr/bin/env; on
  # an impermanence root (wiped every boot) that leaves /usr unpopulated
  # before envfs's own mount runs, and systemd refuses to boot an unpopulated
  # /usr. Force it into place via tmpfiles, which runs earlier than envfs's
  # mount unit, so systemd's early check is satisfied either way.
  # https://github.com/NixOS/nixpkgs/issues/462556
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/env - - - - ${pkgs.coreutils}/bin/env"
  ];

  environment.variables = {
    FLAKE = "/etc/nixos";
    NH_FLAKE = "/etc/nixos";
  };

  environment.persistence."/persist".directories = [ "/etc/nixos" ];
}
