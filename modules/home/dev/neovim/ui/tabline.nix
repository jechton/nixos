# Open files show as tabs. Tab and Shift-Tab switch, <leader>bd closes.
{ lib, mkKeymap, ... }:
{
  # Open files as tabs. <leader>bmn and <leader>bmp reorder them.
  programs.nvf.settings.vim.keymaps = [
    (mkKeymap "n" "<leader>bD" ''function() require("bufdelete").bufdelete(0, true) end'' {
      lua = true;
      desc = "Close buffer, discard changes";
    })
  ];

  programs.nvf.settings.vim.tabline.nvimBufferline = {
    enable = true;
    mappings = {
      closeCurrent = "<leader>bd"; # keeps splits open
      cycleNext = "<Tab>";
      cyclePrevious = "<S-Tab>";
    };
    setupOpts.options = {
      numbers = "none";
      tab_size = 0; # no minimum width, which pads short names
      separator_style = "thin"; # square, a thin line between tabs
      diagnostics = "nvim_lsp";
      # Error and warning counts as "icon count", using the sign column icons.
      diagnostics_indicator = lib.generators.mkLuaInline ''
        function(_, _, counts)
          local signs = vim.diagnostic.config().signs.text
          local parts = {}
          for _, level in ipairs({ "error", "warning" }) do
            if counts[level] then
              local severity = vim.diagnostic.severity[level:sub(1, 1):upper()]
              table.insert(parts, signs[severity] .. counts[level])
            end
          end
          return table.concat(parts, " ")
        end
      '';
      indicator = {
        icon = "▎";
        style = "icon";
      };
      always_show_bufferline = true; # the only place the file name shows
      show_buffer_close_icons = false;
      show_close_icon = false;
      move_wraps_at_ends = true;
      sort_by = "insert_after_current"; # new buffers open next to the current one
      # Sidebars the tabs shift over. Setting the list replaces nvf's default,
      # so neo-tree is repeated here.
      offsets = [
        {
          filetype = "neo-tree";
          text = "File Explorer";
          highlight = "Directory";
          separator = true;
        }
        {
          filetype = "undotree";
          text = "Undo Tree";
          highlight = "Directory";
          separator = true;
        }
      ];
    };
  };
}
