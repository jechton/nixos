{
  # The tab close key, <leader>bd, already keeps splits open and asks about
  # unsaved changes. This adds a variant that discards them.
  programs.nvf.settings.vim = {
    mini.bufremove.enable = true;
    keymaps = [
      {
        mode = "n";
        key = "<leader>bD";
        action = ''function() require("mini.bufremove").delete(0, true) end'';
        lua = true;
        desc = "Close buffer, discard changes";
      }
    ];
  };
}
