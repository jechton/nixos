{ inputs, ... }:
{
  imports = [ inputs.nvf.homeModules.default ];

  programs.nvf = {
    enable = true;
    settings.vim = {
      viAlias = true;
      vimAlias = true;
      # Defaults for every enabled language.
      languages = {
        enableTreesitter = true; # needed by rainbow-delimiters
        enableFormat = true;
        enableExtraDiagnostics = true;
      };
    };
  };
}
