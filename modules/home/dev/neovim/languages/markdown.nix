{ lib, ... }:
{
  programs.nvf.settings.vim = {
    languages.markdown = {
      enable = true;
      lsp.servers = [ "markdown-oxide" ]; # note links, Obsidian style
      format.type = [
        "rumdl"
        "injected" # formats code blocks with their language's formatter
      ];
      extensions.markview-nvim = {
        enable = true;
        # Rendering starts off, toggle with <leader>tm. Hybrid mode shows raw
        # text around the cursor.
        setupOpts.preview = {
          enable = false;
          enable_hybrid_mode = true;
          hybrid_modes = [ "n" ];
        };
      };
    };

    autocmds = [
      {
        event = [ "FileType" ];
        pattern = [ "markdown" ];
        desc = "Map the Markdown render toggles";
        callback = lib.generators.mkLuaInline ''
          function(event)
            vim.keymap.set("n", "<leader>tm", "<cmd>Markview toggle<cr>", {
              buffer = event.buf,
              desc = "Toggle Markdown rendering",
            })
            vim.keymap.set("n", "<leader>tM", "<cmd>Markview splitToggle<cr>", {
              buffer = event.buf,
              desc = "Toggle Markdown rendered split",
            })
          end
        '';
      }
    ];
  };
}
