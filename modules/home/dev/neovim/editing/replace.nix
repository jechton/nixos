# Find and replace. <leader>fR is project-wide with a live preview. :S/old/new/g
# (vim-abolish) keeps case: talk, Talk and TALK become chat, Chat and CHAT.
{
  lib,
  mkKeymap,
  pkgs,
  ...
}:
{
  programs.nvf.settings.vim = {
    utility.grug-far-nvim.enable = true;

    extraPlugins.vim-abolish.package = pkgs.vimPlugins.vim-abolish;

    # :s and :S save their pattern as the last search, which would highlight it
    # across the file. Clear that highlight once the command runs.
    autocmds = [
      {
        event = [ "CmdlineLeave" ];
        pattern = [ ":" ];
        callback = lib.generators.mkLuaInline ''
          function()
            if vim.fn.getcmdline():match("^%s*[%%.,'<>%d$]*%s*[sS]%f[^%w]") and not vim.v.event.abort then
              vim.schedule(vim.cmd.nohlsearch)
            end
          end
        '';
      }
    ];

    keymaps = [
      (mkKeymap "n" "<leader>fR" "<cmd>GrugFar<cr>" { desc = "Find and replace [grug-far]"; })
    ];
  };
}
