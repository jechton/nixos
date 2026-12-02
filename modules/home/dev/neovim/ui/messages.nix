{
  # Neovim's built-in message and command line UI: popups for messages, a
  # small box for the command line.
  programs.nvf.settings.vim = {
    ui.ui2.enable = true;
    options.cmdheight = 0; # no permanent command line row, ui2 draws it on demand

    keymaps = [
      {
        mode = "n";
        key = "<leader>fn";
        action = "<cmd>messages<cr>";
        desc = "Message history";
      }
    ];
  };
}
