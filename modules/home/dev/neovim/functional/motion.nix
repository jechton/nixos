{ config, lib, ... }:
let
  inherit (config.lib.stylix) colors;

  # Halfway between the editor background and the current line: a dimmed current line.
  channel =
    name:
    let
      value = base: lib.toInt colors."${base}-rgb-${name}";
    in
    lib.fixedWidthString 2 "0" (lib.toHexString ((value "base00" + value "base01") / 2));
  shade = "#${channel "r"}${channel "g"}${channel "b"}";
in
{
  programs.nvf.settings.vim = {
    utility.motion = {
      flash-nvim.enable = true; # s jumps to a label, S selects a code block
      precognition = {
        enable = true; # hints showing where the motion keys would jump
        setupOpts = {
          # A faint strip behind the whole hint line.
          highlightColor = {
            fg = colors.withHashtag.base03;
            bg = shade;
          };
          highlightFullVirtLine = true;
          # Priority 0 hides the markers beside the line numbers.
          gutterHints = lib.genAttrs [ "G" "gg" "PrevParagraph" "NextParagraph" ] (text: {
            inherit text;
            prio = 0;
          });
        };
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>th";
        action = "<cmd>Precognition toggle<cr>";
        desc = "Toggle motion hints";
      }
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
