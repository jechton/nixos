{
  programs.nvf.settings.vim = {
    languages.docker.enable = true;
    # nvf formats only Dockerfiles. Prettier comes from the yaml module.
    formatter.conform-nvim.setupOpts.formatters_by_ft.dockercompose = [ "prettier" ];
  };
}
