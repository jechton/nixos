{
  programs.nvf.settings.vim = {
    # Fuzzy finder under <leader>f: ff files, fg text, fb buffers.
    telescope.enable = true;

    keymaps = [
      {
        mode = "n";
        key = "<leader>fo";
        action = "<cmd>Telescope oldfiles<cr>";
        desc = "Recent files [Telescope]";
      }
    ];
  };
}
