{ lib, ... }: {
  programs.nvf.settings.vim.statusline.lualine = {
    enable = true;
    # Breadcrumbs, plus a symbol popup on :Navbuddy. Turns on nvim-navic too.
    integrations.breadcrumbs.navbuddy.enable = true;

    # Sections x and z are nvf's defaults minus the "No Active LSP" text and the
    # file format. A section override replaces the whole default list.
    setupOpts.sections = {
      lualine_x = [
        (lib.generators.mkLuaInline ''
          {
            function()
              local clients = vim.lsp.get_clients({ bufnr = 0 })
              return table.concat(vim.tbl_map(function(c) return c.name end, clients), ", ")
            end,
            icon = " ",
            separator = { left = "" },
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
        {
          "@1" = "";
          draw_empty = true;
          separator = {
            left = "";
            right = "";
          };
        }
        {
          "@1" = "progress";
          separator.left = "";
        }
        [ "location" ]
      ];
    };
  };
}
