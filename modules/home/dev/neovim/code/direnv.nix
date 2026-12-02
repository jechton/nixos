{
  # Loads each project's direnv environment (flake devshells) into Neovim, so
  # LSPs and formatters find the project's own tools.
  programs.nvf.settings.vim.utility.direnv.enable = true;
}
