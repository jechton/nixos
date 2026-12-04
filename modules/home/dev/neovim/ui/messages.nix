# Command line and messages show as popups. Routine messages are hidden.
# <leader>fn shows history.
{ mkKeymap, ... }:
let

  # Routine messages that only confirm what just happened. Lua patterns.
  routineMessages = [
    "written$"
    "%d+ lines? yanked"
    "%d+ fewer lines"
    "%d+ more lines?"
    "%d+ lines? [<>]ed"
    "%d+ lines? less"
    "%d+ changes?;"
  ];
in
{
  programs.nvf.settings.vim = {
    # Floating command line and message popups, shown as notifications.
    ui.noice = {
      enable = true;
      setupOpts = {
        # The statusline shows when a server is busy, so no popup for it.
        lsp.progress.enabled = false;
        presets = {
          bottom_search = false; # search floats like the command box
          lsp_doc_border = true; # border on hover and signature popups
        };
        routes = map (pattern: {
          filter = {
            event = "msg_show";
            kind = "";
            find = pattern;
          };
          opts.skip = true;
        }) routineMessages;
      };
    };
    notify.nvim-notify.enable = true;
    options.cmdheight = 0; # noice draws the command line, so no permanent row

    keymaps = [
      (mkKeymap "n" "<leader>fn" "<cmd>Noice fzf<cr>" { desc = "Message history"; })
    ];
  };
}
