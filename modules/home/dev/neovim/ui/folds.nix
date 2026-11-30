{ lib, ... }:
{
  programs.nvf.settings.vim = {
    ui.nvim-ufo = {
      enable = true;
      # Appends the number of hidden lines to a closed fold.
      # lazy: a first line wider than the window pushes the count off screen.
      setupOpts.fold_virt_text_handler = lib.generators.mkLuaInline ''
        function(text, first, last)
          table.insert(text, { ("  %d lines"):format(last - first), "Comment" })
          return text
        end
      '';
    };

    # Files open unfolded, as ufo requires.
    options = {
      foldlevel = 99;
      foldlevelstart = 99;
    };

    # Open and close every fold without changing foldlevel.
    keymaps = [
      {
        mode = "n";
        key = "zR";
        lua = true;
        action = ''function() require("ufo").openAllFolds() end'';
        desc = "Open all folds";
      }
      {
        mode = "n";
        key = "zM";
        lua = true;
        action = ''function() require("ufo").closeAllFolds() end'';
        desc = "Close all folds";
      }
    ];
  };
}
