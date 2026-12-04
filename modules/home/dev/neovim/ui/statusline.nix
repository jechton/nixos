# One bottom bar with mode, git, diagnostics, a clickable code path, branch and
# language server.
{ lib, ... }:
let
  # A Nerd Font glyph by code point.
  icon = code: lib.generators.mkLuaInline ''"\u{${code}}"'';
  # The same glyph with a gap, to put before a count.
  symbol = code: lib.generators.mkLuaInline ''"\u{${code}} "'';
  # A mouse click on a component runs an Ex command.
  onClick = command: lib.generators.mkLuaInline "function() vim.cmd(${builtins.toJSON command}) end";
in
{
  programs.nvf.settings.vim = {
    options = {
      # The statusline already shows the mode, so skip the "-- INSERT --" message.
      showmode = false;
      # Half-typed keys show in the statusline: cmdheight 0 leaves no other place.
      showcmdloc = "statusline";
    };

    statusline.lualine = {
      enable = true;
      # Breadcrumbs, plus a symbol popup on :Navbuddy. Turns on nvim-navic too.
      integrations.breadcrumbs.navbuddy.enable = true;

      # Square look: no slants or lines, components are spaced apart.
      setupOpts.options = {
        globalstatus = true; # one bar for the whole screen
        section_separators = {
          left = "";
          right = "";
        };
        component_separators = {
          left = "";
          right = "";
        };
      };

      # A section override replaces nvf's whole default list. Color blocks at the
      # ends, a shaded block inside each, and plain bar between.
      setupOpts.sections = {
        lualine_a = [ "mode" ];
        lualine_b = [
          {
            "@1" = "diff";
            symbols = {
              added = symbol "EADC";
              modified = symbol "EADE";
              removed = symbol "EADF";
            };
            separator = "|";
            # gitsigns counts, so unsaved edits show too.
            source = lib.generators.mkLuaInline ''
              function()
                local s = vim.b.gitsigns_status_dict
                return s and { added = s.added, modified = s.changed, removed = s.removed }
              end
            '';
            on_click = onClick "FzfLua git_status";
          }
          {
            "@1" = "diagnostics";
            symbols = lib.mapAttrs (_: symbol) (import ../_diagnostic-icons.nix);
            on_click = onClick "FzfLua diagnostics_document";
          }
        ];
        # Breadcrumbs, where a click jumps to the symbol. Forced because nvf's
        # integration adds the same component without clicks.
        lualine_c = lib.mkForce [
          {
            "@1" = "navic";
            draw_empty = true;
            navic_opts = {
              click = true;
              separator = " → ";
              # The theme leaves navic's colors unset, which paints a box of another
              # shade. Plain text takes the bar's own colors.
              highlight = false;
            };
          }
        ];
        lualine_x = [
          "searchcount"
          (lib.generators.mkLuaInline ''{ function() return "%S" end }'') # pending keys
          {
            "@1" = "branch";
            icon = icon "E725"; # git branch
            on_click = onClick "FzfLua git_branches";
          }
        ];
        lualine_y = [
          {
            "@1" = "lsp_status"; # server names and progress
            # No mark once a server is idle: only some report progress, so only
            # those would get one.
            symbols.done = "";
            icon = icon "F048B"; # server stack
            on_click = onClick "checkhealth vim.lsp";
          }
        ];
        lualine_z = [ "location" ];
      };
    };
  };
}
