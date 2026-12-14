# Color codes are highlighted in their color, including CSS variable uses like
# var(--text), which show the color of their definition. :CccPick opens a
# color picker.
{ pkgs, ... }:
{
  programs.nvf.settings.vim = {
    # Highlighting. Resolves var(--x) to its definition, which ccc's highlighter can't.
    ui.nvim-highlight-colors.enable = true;

    # Two patches (see QUIRKS.md):
    # - get_css_var_color skips short-hex expansion, so `--x: #fff` never
    #   highlights. Pass the flag through.
    # - Highlights only refresh on InsertLeave and TextChangedP. Add
    #   TextChangedI to refresh while typing.
    pluginOverrides.nvim-highlight-colors = pkgs.vimPlugins.nvim-highlight-colors.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace lua/nvim-highlight-colors/color/utils.lua \
          --replace-fail 'return M.get_color_value(hex_color)' 'return M.get_color_value(hex_color, nil, nil, true)'
        substituteInPlace lua/nvim-highlight-colors/init.lua \
          --replace-fail '"TextChangedP",' '"TextChangedP", "TextChangedI",'
      '';
    });

    # Picker only (:CccPick). Its highlighter is off so colors aren't drawn twice.
    utility.ccc = {
      enable = true;
      setupOpts.highlighter.auto_enable = false;
    };
  };
}
