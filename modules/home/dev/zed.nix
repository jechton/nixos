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
      # keep-sorted start block=yes
      auto_update = false;
      diagnostics.inline.enabled = true;
      drag_and_drop_selection.enabled = false;
      # Replaces the default list, so the VCS and OS entries are repeated.
      file_scan_exclusions = [
        "**/.git"
        "**/.jj"
        "**/.DS_Store"
        "**/.next"
        "**/.venv"
        "**/node_modules"
      ];
      format_on_save = "on";
      git.inline_blame.enabled = false;
      indent_guides.coloring = "indent_aware";
      languages = {
        # keep-sorted start block=yes case=no
        "Shell Script".formatter.external.command = "shfmt";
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
        CSS = oxfmt;
        FISH.formatter.external.command = "fish_indent";
        Go.formatter.external.command = "gofumpt";
        GraphQL = oxfmt;
        HTML = oxfmt;
        JavaScript = oxc;
        JSON = oxfmt;
        JSONC = oxfmt;
        Less = oxfmt;
        Markdown = oxfmt // {
          show_completions_on_input = false;
        };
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
        SCSS = oxfmt;
        TOML = oxfmt;
        TSX = oxc;
        TypeScript = oxc;
        YAML = oxfmt;
        # keep-sorted end
      };
      lsp = {
        # keep-sorted start block=yes
        # Matches plain pyright, like the Neovim config.
        basedpyright.settings.basedpyright.analysis.typeCheckingMode = "standard";
        gopls.initialization_options.gofumpt = true;
        nixd.binary.path_lookup = true;
        # keep-sorted end
      };
      minimap.show = "never";
      preferred_line_length = 100;
      soft_wrap = "preferred_line_length";
      tab_size = 2;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      vertical_scroll_margin = 5;
      # keep-sorted end
    };
  };

  home.persistence."/persist".directories = [
    ".config/zed"
    ".local/share/zed"
  ];
}
