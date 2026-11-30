{
  programs.nvf.settings.vim = {
    # Floating command line and message popups.
    ui.noice = {
      enable = true;
      # Search floats like the command box.
      setupOpts.presets.bottom_search = false;
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>fn";
        action = "<cmd>NoiceTelescope<cr>";
        desc = "Messages [Telescope]";
      }
    ];
  };
}
