# File type icons, colored by the theme.
{ lib, ... }:
{
  programs.nvf.settings.vim = {
    # File type icons for pickers, file trees, and status lines. Colors come
    # from highlight groups, so the Stylix theme recolors them.
    mini.icons.enable = true;

    # Plugins that only know nvim-web-devicons (neo-tree, lualine) read mini.icons through this shim.
    luaConfigRC.mini-icons-mock = lib.hm.dag.entryAfter [ "pluginConfigs" ] ''
      require("mini.icons").mock_nvim_web_devicons()
    '';
  };
}
