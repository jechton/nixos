{
  # Runs a project's .nvim.lua, after asking whether to trust it.
  programs.nvf.settings.vim.options.exrc = true;

  # Holds the trust answers.
  home.persistence."/persist".directories = [ ".local/state/nvf" ];
}
