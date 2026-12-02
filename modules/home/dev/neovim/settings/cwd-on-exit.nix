{ lib, ... }:
{
  # On exit, writes the final directory to the file named by $NVIM_CWD_FILE.
  # The fish `nvim` wrapper (modules/home/cli/fish.nix) sets it and cds there.
  programs.nvf.settings.vim.autocmds = [
    {
      event = [ "VimLeavePre" ];
      callback = lib.generators.mkLuaInline ''
        function()
          local file = vim.env.NVIM_CWD_FILE
          if file then
            vim.fn.writefile({ vim.fn.getcwd() }, file)
          end
        end
      '';
    }
  ];
}
