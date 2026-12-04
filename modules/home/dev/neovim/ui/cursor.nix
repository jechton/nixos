# Highlights other uses of the word under the cursor, and flashes copied or
# undone text.
{ lib, ... }:
{
  programs.nvf.settings.vim = {
    options.cursorline = true;
    ui.illuminate.enable = true; # highlights other uses of the word
    visuals.highlight-undo.enable = true; # flashes what undo changed

    # Flashes what was copied.
    autocmds = [
      {
        event = [ "TextYankPost" ];
        callback = lib.generators.mkLuaInline ''
          function()
            vim.hl.on_yank()
          end
        '';
      }
    ];
  };
}
