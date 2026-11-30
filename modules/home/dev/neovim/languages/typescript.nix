{
  programs.nvf.settings.vim.languages = {
    typescript = {
      enable = true;
      format.type = [ "biome-check" ]; # format, sort imports, safe lint fixes
      extraDiagnostics.types = [ "biomejs" ];
    };
    tsx = {
      enable = true;
      format.type = [ "biome-check" ];
    };
  };
}
