{ lib, ... }: {
  # The statusline already shows the mode, so skip the "-- INSERT --" message.
  programs.nvf.settings.vim.options.showmode = false;

  programs.nvf.settings.vim.statusline.lualine = {
    enable = true;
    # Breadcrumbs, plus a symbol popup on :Navbuddy. Turns on nvim-navic too.
    integrations.breadcrumbs.navbuddy.enable = true;

    # Square look: no powerline slants, a thin line between components.
    setupOpts.options = {
      section_separators = {
        left = "";
        right = "";
      };
      component_separators = {
        left = "│";
        right = "│";
      };
    };

    # Sections x and z are nvf's defaults minus the "No Active LSP" text and the
    # file format. A section override replaces the whole default list.
    setupOpts.sections = {
      # Sections a, b and y are nvf's defaults without their slant separators
      # and empty spacer components. y also drops nvf's stray "t" component.
      lualine_a = [ "mode" ];
      lualine_b = [
        {
          "@1" = "filetype";
          colored = true;
          icon_only = true;
          icon.align = "left";
          padding = {
            left = 1;
            right = 0;
          };
          separator.right = ""; # icon and filename read as one unit
        }
        {
          "@1" = "filename";
          padding = {
            left = 0;
            right = 1;
          };
          symbols = {
            modified = " ";
            readonly = " ";
          };
        }
      ];
      lualine_y = [
        {
          "@1" = "branch";
          icon = "•";
        }
      ];
      lualine_x = [
        (lib.generators.mkLuaInline ''
          {
            function()
              local clients = vim.lsp.get_clients({ bufnr = 0 })
              return table.concat(vim.tbl_map(function(c) return c.name end, clients), ", ")
            end,
            icon = " ",
          }
        '')
        {
          "@1" = "diagnostics";
          sources = [
            "nvim_lsp"
            "nvim_diagnostic"
            "vim_lsp"
            "coc"
          ];
          symbols = {
            error = "󰅙  ";
            warn = "  ";
            info = "  ";
            hint = "󰌵 ";
          };
          colored = true;
          update_in_insert = false;
          always_visible = false;
          diagnostics_color = {
            color_error.fg = "red";
            color_warn.fg = "yellow";
            color_info.fg = "cyan";
          };
        }
      ];
      lualine_z = [
        [ "location" ]
      ];
    };
  };
}
