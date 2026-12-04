# Files reopen at the last cursor position. Git messages start at the top.
{ lib, ... }:
{
  programs.nvf.settings.vim = {
    mini.misc.enable = true;
    luaConfigRC.restore-cursor = lib.hm.dag.entryAfter [ "pluginConfigs" ] ''
      require("mini.misc").setup_restore_cursor()
    '';
  };
}
