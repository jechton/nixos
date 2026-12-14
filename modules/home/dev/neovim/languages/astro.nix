{ lib, pkgs, ... }:
{
  programs.nvf.settings.vim = {
    languages.astro = {
      enable = true;
      # nvf runs its formatter list in order. These projects need one of two.
      format.enable = false;
      extraDiagnostics.enable = false; # eslint only, no project uses it
    };

    # oxfmt where the project has an oxfmt config (it skips .astro files silently
    # without one), then Prettier where configured, Biome otherwise.
    formatter.conform-nvim = {
      enable = true;
      presets = {
        # No nvf plugin: the project's config loads its own plugin version.
        prettier.enable = true;
        biome-check.enable = true;
      };
      setupOpts.formatters_by_ft.astro = lib.generators.mkLuaInline ''
        function(bufnr)
          -- conform sets cwd only when it finds the formatter's config.
          if require("conform").get_formatter_info("oxfmt", bufnr).cwd then
            return { "oxfmt" }
          end
          if require("conform").get_formatter_info("prettier", bufnr).cwd then
            return { "prettier" }
          end
          return { "biome-check" }
        end
      '';
    };

    # The server needs TypeScript's JavaScript library: the project's copy, or
    # this one. TypeScript 7 no longer ships it.
    lsp.servers.astro-language-server.before_init = lib.mkForce (
      lib.generators.mkLuaInline ''
        function(_, config)
          local tsdk = (config.root_dir or "") .. "/node_modules/typescript/lib"
          if not vim.uv.fs_stat(tsdk .. "/typescript.js") then
            tsdk = "${pkgs.typescript_5}/lib/node_modules/typescript/lib"
          end
          config.init_options.typescript = { tsdk = tsdk }
        end
      ''
    );

    diagnostics.nvim-lint = {
      linters_by_ft.astro = [ "biomejs" ];
      # Biome only lints projects that configure it.
      linters.biomejs.required_files = [
        "biome.json"
        "biome.jsonc"
      ];
    };
  };
}
