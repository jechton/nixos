{
  programs.nvf.settings.vim = {
    # Searchable list of built-in tips.
    binds.cheatsheet.enable = true;

    keymaps = [
      # The plugin binds this key itself, but only after it has loaded.
      {
        mode = "n";
        key = "<leader>?";
        action = "<cmd>Cheatsheet<cr>";
        desc = "Cheatsheet";
      }
      # Every key that is mapped, searchable.
      {
        mode = "n";
        key = "<leader>fk";
        action = "<cmd>Telescope keymaps<cr>";
        desc = "Keymaps [Telescope]";
      }
    ];
  };
}
