# s jumps to a label, S selects a code block. <leader>th shows hints for where
# motion keys land.
{
  config,
  lib,
  mkKeymap,
  ...
}:
let
  inherit (config.lib.stylix) colors;
in
{
  programs.nvf.settings.vim = {
    utility.motion = {
      flash-nvim.enable = true; # s jumps to a label, S selects a code block
      precognition = {
        enable = true; # hints showing where the motion keys would jump
        setupOpts = {
          startVisible = false; # toggle with <leader>th
          highlightColor.fg = colors.withHashtag.base02;
          # Priority 0 hides the markers beside the line numbers.
          gutterHints = lib.genAttrs [ "G" "gg" "PrevParagraph" "NextParagraph" ] (text: {
            inherit text;
            prio = 0;
          });
        };
      };
    };

    keymaps = [
      (mkKeymap "n" "<leader>th" "<cmd>Precognition toggle<cr>" { desc = "Toggle motion hints"; })
    ];

    # The hint line moves with the cursor and shifts the view by one line, which
    # smooth scrolling reads as an interruption. Hide hints while scrolling.
    autocmds = [
      # The plugin only draws on cursor movement, so draw on entering a buffer too.
      {
        event = [ "BufEnter" ];
        desc = "Draw motion hints without waiting for a cursor move";
        callback = lib.generators.mkLuaInline ''
          function()
            -- Scheduled so the file is on screen. Does nothing while hints are off.
            vim.schedule(function()
              pcall(vim.api.nvim_exec_autocmds, "CursorMoved", { group = "precognition" })
            end)
          end
        '';
      }
      {
        event = [ "User" ];
        pattern = [ "CinnamonScrollPre" ];
        desc = "Hide motion hints during a smooth scroll";
        callback = lib.generators.mkLuaInline ''
          function()
            local precognition = require("precognition")
            vim.g.hints_hidden_for_scroll = precognition.is_visible()
            if vim.g.hints_hidden_for_scroll then precognition.hide() end
          end
        '';
      }
      {
        event = [ "User" ];
        pattern = [ "CinnamonScrollPost" ];
        desc = "Restore motion hints after a smooth scroll";
        callback = lib.generators.mkLuaInline ''
          function()
            if vim.g.hints_hidden_for_scroll then require("precognition").show() end
          end
        '';
      }
    ];
  };
}
