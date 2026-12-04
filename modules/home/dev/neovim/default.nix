{ inputs, ... }:
{
  imports = [ inputs.nvf.homeModules.default ];

  # The keymap builder, as a module argument for every file here.
  _module.args.mkKeymap = inputs.nvf.lib.nvim.binds.mkKeymap;

  programs.nvf = {
    enable = true;
    defaultEditor = true;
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
