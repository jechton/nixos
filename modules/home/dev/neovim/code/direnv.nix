# Loads each project's direnv environment (flake devshells), so language servers
# and formatters find the project's own tools.
{
  programs.nvf.settings.vim.utility.direnv.enable = true;
}
