{
  config,
  lib,
  pkgs,
  ...
}:
let
  # The icon theme only matches gruvbox schemes.
  isGruvbox = lib.hasPrefix "gruvbox" config.burrow.theme.colorScheme;
  # oxfmt formats, and oxlint applies its safe fixes on save.
  oxc = {
    formatter.language_server.name = "oxfmt";
    code_actions_on_format."source.fixAll.oxc" = true;
  };
  # Same formatter without the lint fixes, for languages oxlint does not lint.
  oxfmt.formatter.language_server.name = "oxfmt";

  # Zed reads VS Code style snippets from snippets/<language>.json, the same
  # collection Neovim uses. Zed has no extends mechanism, so each language gets
  # its sets merged into one file.
  friendly = "${pkgs.vimPlugins.friendly-snippets}/snippets";
  snippetSets = {
    # keep-sorted start block=yes
    # Same mix as the Neovim config: HTML for the template, JS/TS for the frontmatter.
    astro = [
      "html.json"
      "javascript/javascript.json"
      "javascript/typescript.json"
    ];
    css = [ "css.json" ];
    go = [ "go.json" ];
    html = [ "html.json" ];
    javascript = [ "javascript/javascript.json" ];
    markdown = [ "markdown.json" ];
    nix = [ "nix.json" ];
    python = [
      "python/python.json"
      "python/comprehension.json"
    ];
    # TSX gets the JS set too (clg, fori, imp live only there).
    tsx = [
      "javascript/javascript.json"
      "javascript/typescript.json"
      "javascript/react-ts.json"
    ];
    typescript = [
      "javascript/javascript.json"
      "javascript/typescript.json"
    ];
    # keep-sorted end
  };
  # Own JS snippets, shared with Neovim. Merged last so they win on a clash.
  ownJs = ./snippets/javascript.json;
  jsLike = [
    "astro"
    "javascript"
    "tsx"
    "typescript"
  ];
  mergeSnippets =
    name: files:
    let
      paths = map (f: "${friendly}/${f}") files ++ lib.optional (lib.elem name jsLike) ownJs;
    in
    pkgs.runCommand "zed-snippets-${name}.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
      jq -s add ${lib.concatStringsSep " " paths} > $out
    '';
in
{
  # Stylix's zed target sets the theme and fonts, so they are not set here.
  programs.zed-editor = {
    enable = true;

    # Read-only symlink into the store, so removing a setting here removes it
    # from the live file. Zed's UI can no longer write settings.
    mutableUserSettings = false;

    # Zed finds these on PATH instead of downloading its own copies.
    extraPackages = [
      # keep-sorted start
      pkgs.basedpyright
      pkgs.gofumpt
      pkgs.gopls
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
      "just"
      "nix"
      "oxc" # runs the project's own oxlint/oxfmt from node_modules
      "toml"
      # keep-sorted end
    ]
    ++ lib.optional isGruvbox "gruvbox-material-icons";

    # Opens in the center pane, so lazygit gets the full editor area.
    userTasks = [
      {
        label = "lazygit";
        command = "lazygit";
        use_new_terminal = true;
        reveal_target = "center";
        hide = "on_success";
      }
    ];

    userKeymaps = [
      # No context: Zed's default ctrl-alt-l (language server menu) has none, and
      # it outranks a Workspace binding.
      {
        bindings."ctrl-alt-l" = [
          "task::Spawn"
          { task_name = "lazygit"; }
        ];
      }
      # VS Code's newline keys. Zed gives ctrl-enter to the inline assistant, and
      # ctrl-shift-enter to the REPL in files with a Jupyter kernel.
      {
        context = "!AcpThread > Editor && mode == full";
        bindings = {
          ctrl-enter = "editor::NewlineBelow";
          ctrl-shift-enter = "editor::NewlineAbove";
        };
      }
    ];

    userSettings = {
      # keep-sorted start block=yes
      agent.expand_terminal_card = false;
      # Claude Code, installed from Zed's ACP registry.
      agent_servers.claude-acp.type = "registry";
      auto_update = false;
      bottom_dock_layout = "full";
      close_panel_on_toggle = true;
      collaboration_panel.button = false;
      cursor_animation.enabled = true;
      diagnostics.inline.enabled = true;
      drag_and_drop_selection.enabled = false;
      edit_predictions.button = false;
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
      icon_theme = lib.mkIf isGruvbox "Gruvbox Material Icon Theme";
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
        # Frontmatter and script completions come from the bundled TS service.
        astro-language-server.settings = {
          javascript.suggest.completeFunctionCalls = true;
          typescript.suggest.completeFunctionCalls = true;
        };
        basedpyright.settings.basedpyright.analysis = {
          # Insert () when accepting a function completion.
          completeFunctionParens = true;
          typeCheckingMode = "standard";
        };
        gopls.initialization_options = {
          gofumpt = true;
          # Insert () with argument placeholders when accepting a function completion.
          usePlaceholders = true;
        };
        # Insert () when accepting a function completion.
        vtsls.settings = {
          javascript.suggest.completeFunctionCalls = true;
          typescript.suggest.completeFunctionCalls = true;
        };
        # keep-sorted end
      };
      markdown_preview.font_family = config.stylix.fonts.sansSerif.name;
      minimap.show = "never";
      preferred_line_length = 100;
      preview_tabs = {
        enable_preview_from_file_finder = true;
        enable_preview_multibuffer_from_code_navigation = true;
      };
      reveal_if_open = true;
      scroll_beyond_last_line = "vertical_scroll_margin";
      search = {
        center_on_match = true;
      };
      soft_wrap = "bounded";
      sticky_scroll.enabled = true;
      tab_bar = {
        show_nav_history_buttons = false;
      };
      tab_size = 2;
      tabs = {
        file_icons = true;
        show_diagnostics = "all";
      };
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      terminal = {
        cursor_shape = "bar";
      };
      title_bar = {
        show_sign_in = false;
      };
      toolbar.selections_menu = false;
      use_smartcase_search = true;
      use_system_path_prompts = false;
      use_system_prompts = false;
      vertical_scroll_margin = 5;
      # keep-sorted end
    };
  };

  xdg.configFile = lib.mapAttrs' (
    name: files: lib.nameValuePair "zed/snippets/${name}.json" { source = mergeSnippets name files; }
  ) snippetSets;

  home.persistence."/persist".directories = [
    ".config/zed"
    ".local/share/zed"
  ];
}
