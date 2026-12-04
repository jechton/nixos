# Completion entries are colored like code.
{ lib, ... }:
let
  # Asks colorful-menu for one part of a completion entry.
  colorful =
    part:
    lib.generators.mkLuaInline ''
      function(ctx) return require("colorful-menu").blink_components_${part}(ctx) end
    '';
in
{
  programs.nvf.settings.vim = {
    # Colors completion entries like code.
    ui.colorful-menu-nvim.enable = true;

    autocomplete.blink-cmp.setupOpts.completion.menu.draw = {
      # The label from colorful-menu already includes the description.
      columns = lib.generators.mkLuaInline ''{ { "kind_icon" }, { "label", gap = 1 } }'';
      components.label = {
        text = colorful "text";
        highlight = colorful "highlight";
      };
    };
  };
}
