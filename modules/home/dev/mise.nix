{
  programs.mise = {
    enable = true;
    globalConfig = {
      tools = {
        aube = "latest";
        node = "lts"; # global default so the mise shim resolves outside project dirs (hooks call node)
        python = "3.14"; # global default so the mise shim resolves outside project dirs (hooks call python3.14)
        uv = "latest";
        usage = "latest";
      };

      settings = {
        auto_install = true; # Automatically install missing tools when running `mise x`, `mise run`

        all_compile = false; # use precompiled binaries; otherwise defaults to a from-source build

        npm = {
          package_manager = "aube";
        };

        python = {
          uv_venv_auto = true;
        };

        trusted_config_paths = [
          "~/.config/mise"
          "~/Projects"
        ];
      };
    };
  };

  home.persistence."/persist".directories = [
    # keep-sorted start
    ".cache/uv"
    ".local/share/mise"
    # keep-sorted end
  ];
}
