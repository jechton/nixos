{
  # Sets the working directory to the project root (git repo, flake.nix and so
  # on), so file and text search cover the whole project.
  programs.nvf.settings.vim.projects.project-nvim = {
    enable = true;
    setupOpts.manual_mode = false;
  };
}
