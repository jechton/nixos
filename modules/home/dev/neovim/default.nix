{ inputs, ... }:
{
  imports = [ inputs.nvf.homeModules.default ];

  home.sessionVariables.EDITOR = "nvim";

  programs.nvf = {
    enable = true;
    settings.vim = {
      viAlias = true;
      vimAlias = true;
      enableLuaLoader = true; # caches compiled Lua for faster startup
      # Defaults for every enabled language.
      languages = {
        enableTreesitter = true; # needed by rainbow-delimiters
        enableFormat = true;
        enableExtraDiagnostics = true;
      };
    };
  };
}
