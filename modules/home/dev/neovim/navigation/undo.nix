{ lib, ... }:
{
  programs.nvf.settings.vim = {
    # Undo history survives closing the file.
    undoFile.enable = true;

    # U redoes, next to the built-in Ctrl-r. This replaces the line-undo U.
    keymaps = [
      {
        mode = "n";
        key = "U";
        action = "<C-r>";
        desc = "Redo";
      }
    ];

    # No history for temporary files: secret editors put plain text there.
    autocmds = [
      {
        event = [
          "BufNewFile"
          "BufReadPre"
        ];
        pattern = [
          "/tmp/*"
          "/var/tmp/*"
          "/dev/shm/*"
          "/run/*"
        ];
        callback = lib.generators.mkLuaInline ''
          function(args)
            vim.bo[args.buf].undofile = false
          end
        '';
      }
    ];
  };
}
