{ lib, pkgs, ... }:
let
  # Filetypes oxfmt formats. Astro is handled in astro.nix: it needs a project config.
  formatted = [
    # keep-sorted start
    "css"
    "dockercompose"
    "graphql"
    "html"
    "javascript"
    "javascriptreact"
    "json"
    "json5"
    "jsonc"
    "less"
    "markdown"
    "mdx"
    "scss"
    "toml"
    "typescript"
    "typescriptreact"
    "vue"
    "yaml"
    # keep-sorted end
  ];
  # nvf language modules whose formatter oxfmt replaces.
  # nvf language modules whose formatter oxfmt replaces.
  nvfFormatted = [
    # keep-sorted start
    "css"
    "html"
    "json"
    "markdown"
    "toml"
    "tsx"
    "typescript"
    "yaml"
    # keep-sorted end
  ];
  linted = [
    "javascript"
    "javascriptreact"
    "typescript"
    "typescriptreact"
    "vue"
  ];
in
{
  programs.nvf.settings.vim = {
    # conform and nvim-lint use the project's node_modules copy first, then these.
    extraPackages = [
      pkgs.oxfmt
      pkgs.oxlint
    ];

    # nvf formats these itself, so its own formatting is off and conform gets oxfmt.
    languages = lib.genAttrs nvfFormatted (_: {
      format.enable = false;
    });
    formatter.conform-nvim.setupOpts.formatters_by_ft = lib.genAttrs formatted (_: [ "oxfmt" ]);

    diagnostics.nvim-lint = {
      enable = true;
      linters_by_ft = lib.genAttrs linted (_: [ "oxlint" ]);
    };
  };
}
