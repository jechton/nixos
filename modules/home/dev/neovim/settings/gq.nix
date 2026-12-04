# gq rewraps text with Neovim's own wrapping, not the language server.
{ lib, ... }:
{
  # Neovim points formatexpr at the language server when one attaches, so gq
  # sends the range to it. Keep gq on the built-in text wrapping, which keeps
  # the indent of wrapped block scalar lines. Whole-file formatting goes
  # through conform instead.
  programs.nvf.settings.vim.autocmds = [
    {
      event = [ "LspAttach" ];
      callback = lib.generators.mkLuaInline ''
        function(args)
          vim.bo[args.buf].formatexpr = ""
        end
      '';
    }
  ];
}
