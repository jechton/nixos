# On exit, the fish nvim wrapper changes the shell to Neovim's last directory.
{ lib, ... }:
{
  # Writes the directory to the file named by $NVIM_CWD_FILE. The fish wrapper
  # (modules/home/cli/fish.nix) sets it and cds there.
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
