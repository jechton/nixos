{ pkgs, ... }:
let
  # oxfmt formats, and oxlint applies its safe fixes on save.
  oxc = {
    formatter.language_server.name = "oxfmt";
    code_actions_on_format."source.fixAll.oxc" = true;
  };
  # Same formatter without the lint fixes, for languages oxlint does not lint.
  oxfmt.formatter.language_server.name = "oxfmt";
in
{
  # Stylix's zed target sets the theme and fonts, so they are not set here.
  programs.zed-editor = {
    enable = true;

    # Zed finds these on PATH instead of downloading its own copies.
    extraPackages = [
      # keep-sorted start
      pkgs.basedpyright
      pkgs.gofumpt
      pkgs.gopls
      pkgs.harper
      pkgs.nixd
      pkgs.nixfmt
      pkgs.ruff
      pkgs.shfmt
      # keep-sorted end
    ];

    extensions = [
      # keep-sorted start
      "astro"
      "caddyfile"
      "csv"
      "docker-compose"
      "dockerfile"
      "fish"
      "harper"
      "just"
      "nix"
      "oxc" # runs the project's own oxlint/oxfmt from node_modules
      # keep-sorted end
    ];

    userSettings = {
      auto_update = false;
      format_on_save = "on";
      tab_size = 2;
      soft_wrap = "preferred_line_length";
      preferred_line_length = 100;
      vertical_scroll_margin = 5;
      drag_and_drop_selection.enabled = false;
      minimap.show = "never";
      diagnostics.inline.enabled = true;
      indent_guides.coloring = "indent_aware";
      git.inline_blame.enabled = false;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };

      # Replaces the default list, so the VCS and OS entries are repeated.
      file_scan_exclusions = [
        "**/.git"
        "**/.jj"
        "**/.DS_Store"
        "**/.next"
        "**/.venv"
        "**/node_modules"
      ];

      languages = {
        # The oxc extension does not attach oxfmt to Astro. The project needs
        # oxfmt and @astrojs/compiler-rs installed (any package manager) and "astro": true in .oxfmtrc.json.
        Astro.formatter.external = {
          command = "npx";
          arguments = [
            "--no-install"
            "oxfmt"
            "--stdin-filepath"
            "{buffer_path}"
          ];
        };
        FISH.formatter.external.command = "fish_indent";
        Go.formatter.external.command = "gofumpt";
        CSS = oxfmt;
        GraphQL = oxfmt;
        HTML = oxfmt;
        JSON = oxfmt;
        JSONC = oxfmt;
        JavaScript = oxc;
        Less = oxfmt;
        Markdown = oxfmt // {
          show_completions_on_input = false;
        };
        SCSS = oxfmt;
        TOML = oxfmt;
        Nix = {
          # nixd only. The Nix extension enables nil by default, which isn't installed.
          language_servers = [
            "nixd"
            "!nil"
            "..."
          ];
          formatter.external = {
            command = "nixfmt";
            arguments = [ "-" ]; # read stdin, keep nixfmt's own indent
          };
        };
        Python = {
          language_servers = [
            "basedpyright"
            "ruff"
            "!pyright"
            "!ty"
            "..."
          ];
          formatter.language_server.name = "ruff";
          code_actions_on_format = {
            "source.fixAll.ruff" = true;
            "source.organizeImports.ruff" = true;
          };
        };
        "Shell Script".formatter.external.command = "shfmt";
        TSX = oxc;
        TypeScript = oxc;
        YAML = oxfmt;
      };

      lsp = {
        # Matches plain pyright, like the Neovim config.
        basedpyright.settings.basedpyright.analysis.typeCheckingMode = "standard";
        gopls.initialization_options.gofumpt = true;
        nixd.binary.path_lookup = true;
      };
    };
  };

  home.persistence."/persist".directories = [
    ".config/zed"
    ".local/share/zed"
  ];
}
