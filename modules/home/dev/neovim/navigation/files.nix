{
  programs.nvf.settings.vim = {
    # Folders as editable text. Opens in place of a directory.
    utility.oil-nvim.enable = true;

    # Tree in a sidebar.
    filetree.neo-tree = {
      enable = true;
      setupOpts.filesystem.hijack_netrw_behavior = "disabled"; # oil's job
    };

    keymaps = [
      {
        mode = "n";
        key = "-";
        action = "<cmd>Oil<CR>";
        desc = "Open parent folder";
      }
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle reveal<CR>";
        desc = "File tree";
      }
    ];
  };
}
