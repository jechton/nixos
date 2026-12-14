# Color codes are highlighted in their color, including CSS variable uses like
# var(--text), which show the color of their definition. :CccPick opens a
# color picker.
{ pkgs, ... }:
{
  programs.nvf.settings.vim = {
    # Highlighting. Resolves var(--x) to its definition, which ccc's highlighter can't.
    ui.nvim-highlight-colors.enable = true;

    # Three patches (see QUIRKS.md):
    # - get_css_var_color skips short-hex expansion, so `--x: #fff` never
    #   highlights. Pass the flag through.
    # - Highlights only refresh on InsertLeave and TextChangedP. Add
    #   TextChangedI to refresh while typing.
    # - Definitions like `--x: light-dark(#fff, #000)` never match. Look for
    #   one first and pick the arm that fits vim.o.background.
    pluginOverrides.nvim-highlight-colors = pkgs.vimPlugins.nvim-highlight-colors.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace lua/nvim-highlight-colors/color/utils.lua \
          --replace-fail 'return M.get_color_value(hex_color)' 'return M.get_color_value(hex_color, nil, nil, true)'
        substituteInPlace lua/nvim-highlight-colors/init.lua \
          --replace-fail '"TextChangedP",' '"TextChangedP", "TextChangedI",'
        substituteInPlace lua/nvim-highlight-colors/color/utils.lua \
          --replace-fail 'local var_name_regex = string.gsub(var_name, "%-", "%%-")' 'local var_name_regex = string.gsub(var_name, "%-", "%%-")
        for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
          local light, dark = line:match(var_name_regex .. ":%s*light%-dark%(%s*([^,]-)%s*,%s*([^,]-)%s*%)")
          if light then
            return M.get_color_value(vim.o.background == "light" and light or dark, nil, nil, true)
          end
        end'
      '';
    });

    # Picker only (:CccPick). Its highlighter is off so colors aren't drawn twice.
    utility.ccc = {
      enable = true;
      setupOpts.highlighter.auto_enable = false;
    };
  };
}
