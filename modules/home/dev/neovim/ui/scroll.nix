{
  programs.nvf.settings.vim = {
    options.scrolloff = 8; # lines kept visible around the cursor

    # Smooth scrolling.
    visuals.cinnamon-nvim = {
      enable = true;
      setupOpts = {
        keymaps.basic = true;
        options.max_delta.time = 100;
      };
    };
  };
}
