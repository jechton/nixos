{ lib, ... }:
{
  # nvim-treesitter's indentexpr reads a syntax tree that is stale while gq
  # splits a line, so wrapped block scalar lines lose their indent. Neovim's
  # own YAML indenter reads the buffer text instead. Scheduled so it runs after
  # treesitter sets its indentexpr.
  programs.nvf.settings.vim.autocmds = [
    {
      event = [ "FileType" ];
      pattern = [ "yaml" ];
      callback = lib.generators.mkLuaInline ''
        function(args)
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(args.buf) and vim.fn.exists("*GetYAMLIndent") == 1 then
              vim.bo[args.buf].indentexpr = "GetYAMLIndent(v:lnum)"
            end
          end)
        end
      '';
    }
  ];
}
