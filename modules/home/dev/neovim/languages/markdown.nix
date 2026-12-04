{ lib, pkgs, ... }:
{
  # User-wide rumdl config, read by the LSP server, the formatter, and the CLI.
  xdg.configFile."rumdl/rumdl.toml".source = (pkgs.formats.toml { }).generate "rumdl.toml" {
    global.disable = [
      "MD013" # line length limit
      "MD024" # duplicate headings
      "MD033" # inline HTML
      "MD041" # first line must be a heading
    ];
  };

  programs.nvf.settings.vim = {
    languages.markdown = {
      enable = true;
      lsp.servers = [
        "markdown-oxide" # note links, Obsidian style
        "rumdl" # lint errors while typing
      ];
      extraDiagnostics.enable = false; # rumdl LSP covers it, and this only ran on save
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

    # nvim-navic takes symbols from one server per buffer and warns when a second
    # one offers them. markdown-oxide supplies the symbols, so hide rumdl's.
    # on_init, because on_attach runs after the LspAttach autocmd that attaches navic.
    lsp.servers.rumdl.on_init = lib.generators.mkLuaInline ''
      function(client)
        client.server_capabilities.documentSymbolProvider = false
      end
    '';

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
