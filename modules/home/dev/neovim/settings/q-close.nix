# q closes help, quickfix and location list windows.
{ lib, ... }:
{
  programs.nvf.settings.vim.autocmds = [
    {
      event = [ "FileType" ];
      pattern = [
        "help"
        "qf"
      ];
      callback = lib.generators.mkLuaInline ''
        function(args)
          -- A help file opened for editing keeps q for macros.
          if vim.bo[args.buf].buftype == "" then return end
          vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, nowait = true, desc = "Close window" })
        end
      '';
    }
  ];
}
