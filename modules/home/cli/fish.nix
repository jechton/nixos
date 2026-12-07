# Fish and the tools its abbreviations and functions call. Shared by the
# desktop hosts and the standalone Pi config (home/pi), so it must not read
# osConfig or use desktop-only options.
{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  inherit (lib) getExe;

  # Body shared by the nvim, vi and vim functions: runs the command it was
  # called as, then cds to the directory nvim ended in (see
  # modules/home/dev/neovim/settings/cwd-on-exit.nix). Other editors leave the
  # file empty, so no cd happens.
  nvimBody = ''
    set -l editor (status current-function)
    set -l file (mktemp)
    NVIM_CWD_FILE=$file command $editor $argv
    set -l code $status
    set -l dir (cat $file)
    rm -f $file
    if test -d "$dir"; and test "$dir" != "$PWD"
      cd $dir
    end
    return $code
  '';

  # Appended by the --help and -h abbreviations. The trailing test makes the
  # command's exit status the real command's, not bat's, so history filters
  # such as sponge see failures.
  helpPipe = "2>&1 | bat --style=plain --language=help; test $pipestatus[1] -eq 0";

  # Built-in television channels for tools this system doesn't use.
  unusedChannels = [
    # keep-sorted start
    "aerospace-windows"
    "apt-packages"
    "aws-buckets"
    "aws-instances"
    "aws-profiles"
    "bash-history"
    "brew-packages"
    "cargo-commands"
    "cargo-crates"
    "crontab"
    "diskutil"
    "distrobox-list"
    "dnf-packages"
    "fj-issues"
    "fj-prs"
    "flatpak"
    "gradle-tasks"
    "guix"
    "k8s-contexts"
    "k8s-deployments"
    "k8s-pods"
    "k8s-services"
    "launchd-services"
    "node-packages"
    "npm-packages"
    "nu-history"
    "opencode-sessions"
    "pacman-packages"
    "pip-packages"
    "podman-containers"
    "podman-images"
    "podman-networks"
    "podman-volumes"
    "python-venvs"
    "rustup"
    "sesh"
    "snap"
    "snap-interfaces"
    "snap-services"
    "tea-issues"
    "tea-prs"
    "zsh-history"
    # keep-sorted end
  ];
in
{
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  home = {
    packages = [
      # keep-sorted start
      pkgs._7zz-rar
      pkgs.unzip
      # keep-sorted end
    ];

    shell.enableFishIntegration = true;
    shellAliases = {
      # keep-sorted start
      archive = "${getExe pkgs._7zz-rar} a -mx=9";
      cat = "${getExe pkgs.bat} -pp";
      df = getExe pkgs.duf;
      diff = getExe pkgs.bat-extras.batdiff;
      du = getExe pkgs.dust;
      man = getExe pkgs.bat-extras.batman;
      # With a pager, bat drops the file name headers and line numbers.
      rg = "${getExe pkgs.bat-extras.batgrep} --paging=never";
      tree = "eza --tree";
      # keep-sorted end
    };
    sessionVariables = {
      # Hide starship timeout warnings, they print on every slow prompt.
      STARSHIP_LOG = "error";
      # zoxide: store real paths so symlinks don't create duplicate entries,
      # and never learn the home dir itself, the store, or tmp.
      _ZO_EXCLUDE_DIRS = "${config.home.homeDirectory}:/nix/store/*:/tmp/*";
      _ZO_RESOLVE_SYMLINKS = "1";

      PAGER = "bat";
      # Designate Unicode Private Use Areas as printable so Nerd Font icon
      # glyphs display properly instead of being hidden by less.
      LESSUTFCHARDEF = "E000-F8FF:p,F0000-FFFFD:p,100000-10FFFD:p";
    };
  };

  programs = {
    fish = {
      enable = true;
      # Listed here, not in home.packages, so fish sources them without
      # XDG_DATA_DIRS covering the Nix profile (not the case on Debian).
      plugins =
        map
          (name: {
            inherit name;
            inherit (pkgs.fishPlugins.${name}) src;
          })
          [
            # keep-sorted start
            "autopair"
            "bang-bang"
            "bass"
            "puffer"
            "sponge"
            # keep-sorted end
          ];
      # fish
      interactiveShellInit = ''
        set fish_greeting
        # sponge purges a failed command from history after this many
        # subsequent commands, instead of immediately
        set --universal sponge_delay 10
        set --universal sponge_filters sponge_filter_help_pipe sponge_filter_failed sponge_filter_matched
      '';

      # fish
      shellInit = ''
        eval (${lib.getExe pkgs.bat-extras.batpipe})
      '';

      shellAbbrs = {
        cpr = "cp -rf";
        rmr = "rm -rf";
        md = "mkdir -p";
        rd = "rmdir";

        lg = "lazygit";
        gp = "git push";
        gpf = "git push --force-with-lease";
        "gpf!" = "git push --force";
        gu = "git pull";
        gs = "git switch";
        gst = "git status -s";

        mr = "mise run";

        q = "exit";
        c = "clear";

        "--help" = {
          position = "anywhere";
          regex = "^--help$";
          expansion = "--help ${helpPipe}";
        };

        "-h" = {
          position = "anywhere";
          regex = "^-h$";
          expansion = "-h ${helpPipe}";
        };
      };

      functions = {
        nvim = {
          description = "Run nvim, then cd to the directory it ended in";
          body = nvimBody;
        };

        vi = {
          description = "Run vi (an nvim alias), then cd to the directory it ended in";
          body = nvimBody;
        };

        vim = {
          description = "Run vim (an nvim alias), then cd to the directory it ended in";
          body = nvimBody;
        };

        fish_command_not_found = {
          description = "List packages providing the missing command, then suggest running it via comma";
          # fish
          body = ''
            set -l attrs (${lib.getExe' pkgs.nix-index "nix-locate"} --minimal --no-group --type x --type s --whole-name --at-root "/bin/$argv[1]" 2>/dev/null | string replace -r '\.out$' ''' | sort -u)
            if test -z "$attrs"
              echo "fish: Unknown command: $argv[1]" >&2
              return 127
            end
            echo "The program '$argv[1]' is not installed. It is provided by:" >&2
            printf '  %s\n' $attrs >&2
            echo "Run it once with comma: , "(string escape -- $argv | string join ' ') >&2
          '';
        };

        fish_should_add_to_history = {
          description = "Record --help and -h commands without the bat pipe their abbreviations add";
          # fish
          body = ''
            set -l suffix ' ${helpPipe}'
            if string match -q -- "*$suffix" $argv
              history append (string replace -- $suffix ''' $argv)
              return 1
            end
            return 0
          '';
        };

        sponge_filter_help_pipe = {
          description = "Purge failed --help commands under the name fish_should_add_to_history recorded";
          argumentNames = [
            "command"
            "exit_code"
          ];
          # fish
          body = ''
            set -l suffix ' ${helpPipe}'
            string match -q -- "*$suffix" $command; or return 1
            test $exit_code -ne 0; or return 1
            set --global _sponge_current_command (string replace -- $suffix ''' $command)
          '';
        };

        starship_transient_prompt_func = {
          body = "starship module character";
        };

        backup = {
          description = "Backup file";
          argumentNames = "item";
          # fish
          body = ''
            cp -r "$item" "$item.bak.(date +%Y%m%d%H%M%S)"
          '';
        };

        help = {
          description = "Show command help with syntax highlighting";
          argumentNames = [ "cmd" ];
          # fish
          body = ''
            if test -z "$cmd"
              echo "Usage: help <command>"
              return 1
            end
            $cmd --help 2>&1 | bat --style=plain --language=help
          '';
        };

        mkcd = {
          description = "Create directory and cd into it";
          argumentNames = [ "dir" ];
          # fish
          body = ''
            if test -z "$dir"
              echo "Usage: mkcd <directory>"
              return 1
            end
            mkdir -p -- "$dir" && cd -- "$dir"
          '';
        };

        tmpcd = {
          description = "Create a temporary directory and cd into it";
          body = "cd (mktemp -d)";
        };

        persist-audit = {
          description = "Summarize files under a directory (default ~) that won't survive a reboot";
          argumentNames = [ "dir" ];
          # fish
          body = ''
            test -n "$dir"; or set dir ~
            # Persisted paths are separate mounts or symlinks, so staying on one
            # filesystem and matching regular files only leaves what gets wiped.
            # Output: size, file count, folder (two levels deep), biggest first.
            ${getExe pkgs.fd} --base-directory $dir --strip-cwd-prefix --type f --hidden \
              --one-file-system --exclude .cache -X stat --printf '%s\t%n\n' \
              | ${getExe pkgs.gawk} -F\t '
                {
                  n = split($2, part, "/")
                  key = n > 2 ? part[1] "/" part[2] : part[1]
                  size[key] += $1
                  count[key]++
                }
                END { for (k in size) printf "%d\t%6d  %s\n", size[k], count[k], k }' \
              | sort -rn | numfmt -d \t --field=1 --to=iec --padding=5
          '';
        };

        spf = {
          description = "Superfile, cd to the last directory on quit";
          # fish
          body = ''
            set -lx SPF_LAST_DIR ~/.local/state/superfile/lastdir
            command superfile $argv
            if test -f $SPF_LAST_DIR
              source $SPF_LAST_DIR
              rm -f -- $SPF_LAST_DIR
            end
          '';
        };

        fe = {
          description = "Find and edit file with fzf preview";
          # fish
          body = ''
            set -l file (${getExe pkgs.fd} --type f --hidden --follow --exclude .git | ${getExe pkgs.fzf} --query "$argv" --preview '${getExe pkgs.bat} --color=always --style=numbers --line-range=:500 {}')
            if test -n "$file"
              $EDITOR -- "$file"
            end
          '';
        };

        fcd = {
          description = "Find directory and cd into it";
          # fish
          body = ''
            set -l dir (${getExe pkgs.fd} --type d --hidden --follow --exclude .git | ${getExe pkgs.fzf} --query "$argv" --preview '${getExe pkgs.eza} --tree --level=1 --color=always -- {}')
            if test -n "$dir"
              cd -- "$dir"
            end
          '';
        };

        extract = {
          description = "Extract an archive based on its extension, -d deletes it afterwards";
          # fish
          body = ''
            argparse d/delete -- $argv; or return
            set -l file $argv[1]
            if test -z "$file"
              echo "Usage: extract [-d|--delete] <file>"
              return 1
            end
            if not test -f "$file"
              echo "extract: no such file: $file"
              return 1
            end
            # Archives unpack into a new folder named after them, so their
            # contents never scatter over or overwrite the current one.
            set -l dest (string replace -ri '\.(tar(\.(gz|bz2|xz|zst))?|tgz|tbz2|txz|tzst|(7z|zip)\.001|zip|7z|(part\d+\.)?rar)$' "" -- (path basename -- $file))
            set -l unpack
            # Regex for the other volumes of a split archive.
            set -l volumes
            switch (string lower -- $file)
              case '*.tar' '*.tar.gz' '*.tgz' '*.tar.bz2' '*.tbz2' '*.tar.xz' '*.txz' '*.tar.zst' '*.tzst'
                set unpack ${getExe pkgs.gnutar} -xvf $file -C $dest
              case '*.7z.001' '*.zip.001'
                set unpack ${getExe pkgs._7zz-rar} x -o$dest -- $file
                set volumes '\.\d{3}'
              case '*.zip'
                set unpack ${getExe pkgs._7zz-rar} x -o$dest -- $file
                set volumes '\.z\d+'
              case '*.7z' '*.rar'
                set unpack ${getExe pkgs._7zz-rar} x -o$dest -- $file
                set volumes '\.part\d+\.rar'
              # Single compressed files, decompressed beside the original.
              case '*.gz'
                set unpack ${getExe pkgs.pigz} -dk -- $file
                set dest
              case '*.bz2'
                set unpack ${lib.getExe' pkgs.bzip2 "bzip2"} -dk -- $file
                set dest
              case '*.xz'
                set unpack ${lib.getExe' pkgs.xz "xz"} -dk -- $file
                set dest
              case '*.zst'
                set unpack ${getExe pkgs.zstd} -dk -- $file
                set dest
              case '*'
                echo "extract: unsupported archive type: $file"
                return 1
            end
            if set -q dest[1]
              if test -e "$dest"
                echo "extract: already exists: $dest"
                return 1
              end
              mkdir -- $dest; or return
            end
            if not $unpack
              # A half-filled folder would block the next attempt. Removing it
              # is safe: it did not exist before this run.
              set -q dest[1]; and command rm -rf -- $dest
              return 1
            end
            # An archive holding a single folder would nest it inside $dest,
            # so that folder takes the place of $dest.
            if set -q dest[1]
              set -l entries $dest/* $dest/.*
              if test (count $entries) -eq 1; and test -d "$entries"; and not test -L "$entries"
                set -l tmp (mktemp -u -p .)
                command mv -- $dest $tmp
                and command mv -- $tmp/(path basename -- $entries) $dest
                and command rmdir -- $tmp
                or return
              end
            end
            if set -q _flag_delete
              set -l parts $file
              if set -q volumes[1]
                set -l stem (string replace -ri '(\.part\d+\.rar|\.001|\.zip)$' "" -- $file)
                set -l near $stem.*
                set -a parts (string match -ri -- "^"(string escape --style=regex -- $stem)$volumes'$' $near)
              end
              # -f: $file is usually listed twice, as itself and as a volume.
              command rm -f -- $parts
            end
          '';
        };

        mvp = {
          description = "mv that creates missing destination folders";
          wraps = "mv";
          # fish
          body = ''
            set -l paths (string match -v -- '-*' $argv)
            if test (count $paths) -lt 2
              echo "Usage: mvp <source>... <destination>"
              return 1
            end
            # A trailing slash or several sources mean the destination is a folder.
            set -l dir $paths[-1]
            if test (count $paths) -eq 2; and not string match -q '*/' -- $dir
              set dir (path dirname -- $dir)
            end
            mkdir -p -- $dir; and command mv $argv
          '';
        };

        tldr = {
          description = "View a tldr page; with no argument, fuzzy-search pages with fzf";
          # fish
          body = ''
            set -l tealdeer ${getExe pkgs.tealdeer}
            if test (count $argv) -eq 0
              set -l page ($tealdeer --list | ${getExe pkgs.fzf} --preview "env PAGER=cat $tealdeer {}")
              test -n "$page"; or return
              set argv $page
            end
            # tealdeer pages through $PAGER; override the global "bat" pager so its
            # line numbers don't clutter the page's own formatting.
            env PAGER='bat --plain' $tealdeer $argv
          '';
        };

        "," = {
          description = "Run a command once via comma; with no argument, fuzzy-search binaries by name with fzf first";
          # fish
          body = ''
            if test (count $argv) -gt 0
              command , $argv
              return
            end
            # fzf substitutes {q}/{} as shell-quoted tokens, so the fixed parts of
            # the regex must sit in their own adjacent quotes for the shell to
            # concatenate them. Start from empty stdin so fzf doesn't fall back to
            # its default file-listing command before the first keystroke.
            set -l pick (printf ''' | ${getExe pkgs.fzf} --disabled --ansi \
              --header 'fuzzy-search nix packages by binary name (comma)' \
              --bind 'change:reload:[ -n {q} ] && ${lib.getExe' pkgs.nix-index "nix-locate"} --regex --type x --type s "/bin/"{q}"[^/]*\$" 2>/dev/null | sed "s#.*/##" | sort -u || true' \
              --preview '${lib.getExe' pkgs.nix-index "nix-locate"} --regex --type x --type s "/bin/"{}"\$" 2>/dev/null')
            test -n "$pick"; or return
            command , $pick
          '';
        };

        fge = {
          description = "Find and edit a file by content match, searching interactively as you type";
          # fish
          body = ''
            # Drive ripgrep from fzf's query on every keystroke, like fe drives fd.
            # Any argument seeds the initial query. Guard the empty query so an
            # unfiltered whole-tree search never runs.
            set -l reload '[ -n {q} ] && ${getExe pkgs.ripgrep} --color=always --line-number --no-heading -- {q} 2>/dev/null || true'
            set -l selection (printf ''' | ${getExe pkgs.fzf} --ansi --disabled --delimiter : \
              --query "$argv" \
              --bind "start:reload:$reload" --bind "change:reload:$reload" \
              --preview '${getExe pkgs.bat} --color=always --style=numbers --highlight-line {2} -- {1}' \
              --preview-window 'up,60%,+{2}-10')
            if test -n "$selection"
              set -l parts (string split -m2 : -- $selection)
              $EDITOR +$parts[2] -- $parts[1]
            end
          '';
        };

        fkill = {
          description = "Interactively pick and kill processes with fzf";
          # fish
          body = ''
            set -l pids (ps -eo pid,ppid,%cpu,%mem,comm --sort=-%cpu \
              | ${getExe pkgs.fzf} --multi --header-lines=1 \
              | awk '{print $1}')
            test -n "$pids"; or return
            kill -9 $pids
          '';
        };
      };
    };

    starship = {
      enable = true;
      enableTransience = true;
      presets = [ "pure-preset" ];
      settings = {
        # Cap how long a slow git call can hold the prompt. On timeout the
        # module is skipped for that prompt.
        command_timeout = 300;
        character = {
          success_symbol = "[λ](purple)";
          error_symbol = "[λ](red)";
          vimcmd_symbol = "[λ](green)";
        };
      };
    };

    # keep-sorted start block=yes newline_separated=yes
    bat = {
      enable = true;
      # The stylix theme's lineHighlight (base03) equals its comment color, so
      # comments on batgrep's matched lines vanish. Use base01 instead.
      config.theme = lib.mkForce "base16-stylix-hl";
      themes.base16-stylix-hl.src =
        pkgs.runCommand "base16-stylix-hl.tmTheme"
          {
            theme = config.programs.bat.themes.base16-stylix.src;
            from = config.lib.stylix.colors.withHashtag.base03;
            to = config.lib.stylix.colors.withHashtag.base01;
          }
          ''
            awk -v from="$from" -v to="$to" '
              /<key>lineHighlight<\/key>/ { hl = 1 }
              hl && /<string>/ { sub(from, to); hl = 0 }
              { print }
            ' "$theme" > $out
          '';
      extraPackages = with pkgs.bat-extras; [
        batpipe
        batwatch
      ];
    };

    eza = {
      enable = true;
      icons = "auto";
      git = true;
      extraOptions = [ "--group-directories-first" ];
    };

    fd = {
      enable = true;
      ignores = [
        ".git/"
        "node_modules/"
        "dist/"
        "build/"
        "result/"
        ".next/"
        "__pycache__/"
        ".pytest_cache/"
        ".mypy_cache/"
        ".ruff_cache/"
        "*.pyc"
        ".venv/"
        "venv/"
        "*.swp"
        ".cache/"
        "*.cache"
      ];
      extraOptions = [
        "--follow"
        "--hyperlink=auto"
      ];
    };

    fzf = {
      enable = true;
      # television owns Ctrl+T and Ctrl+R
      enableFishIntegration = false;
      defaultCommand = "${getExe pkgs.fd} --type=f --hidden --exclude=.git";
      defaultOptions = [
        "--height=30%"
        "--layout=reverse"
        "--info=inline"
      ];
    };

    nix-index = {
      enable = true;
      # fish_command_not_found below replaces the stock handler to add a comma hint
      enableFishIntegration = false;
    };

    nix-index-database.comma.enable = true;

    # thefuck replacement: `f` offers a corrected version of the last command.
    pay-respects.enable = true;

    ripgrep = {
      enable = true;
      arguments = [
        "--smart-case"
        "--hidden"
        "--glob=!.git/*"
        "-z"
        "--max-columns=150"
        "--max-columns-preview"
      ];
    };

    superfile = {
      enable = true;
      zoxidePackage = config.programs.zoxide.package;
      settings = {
        auto_check_update = false;
        cd_on_quit = true;
        editor = "";
        zoxide_support = true;
        theme = "stylix";
      };
      themes.stylix =
        let
          inherit (config.lib.stylix.colors.withHashtag)
            base00
            base01
            base03
            base04
            base05
            base08
            base0B
            base0C
            base0D
            base0E
            ;
        in
        {
          code_syntax_highlight = "catppuccin-mocha";

          full_screen_fg = base04;
          full_screen_bg = base00;

          gradient_color = [
            base0D
            base0E
          ];
          directory_icon_color = "";

          file_panel_fg = base04;
          file_panel_bg = base00;
          file_panel_border = base03;
          file_panel_border_active = base0D;
          file_panel_top_directory_icon = base0B;
          file_panel_top_path = base0D;
          file_panel_item_selected_fg = base0C;
          file_panel_item_selected_bg = base00;

          footer_fg = base04;
          footer_bg = base00;
          footer_border = base03;
          footer_border_active = base0B;

          sidebar_fg = base04;
          sidebar_bg = base00;
          sidebar_title = base0C;
          sidebar_border = base00;
          sidebar_border_active = base08;
          sidebar_item_selected_fg = base0C;
          sidebar_item_selected_bg = base00;
          sidebar_divider = base03;

          modal_fg = base04;
          modal_bg = base00;
          modal_border_active = base03;
          modal_cancel_fg = base01;
          modal_cancel_bg = base08;
          modal_confirm_fg = base01;
          modal_confirm_bg = base0C;

          help_menu_hotkey = base0C;
          help_menu_title = base08;

          cursor = base05;
          correct = base0B;
          error = base08;
          hint = base0C;
          cancel = base08;
        };
    };

    tealdeer = {
      enable = true;
      settings = {
        display = {
          use_pager = true;
          compact = true;
        };
        updates.auto_update = true;
      };
    };

    television = {
      enable = true;
      enableFishIntegration = true;
      channels.alias = {
        metadata = {
          name = "alias";
          description = "Select from shell aliases.";
        };
        # Fish prints `alias name value` (no `=`), and an interactive shell
        # also emits terminal escape sequences, so keep only alias lines.
        source = {
          command = "$SHELL -ic alias | grep '^alias '";
          output = "{split: :1}";
        };
        preview.command = "$SHELL -ic alias | grep '^alias {split: :1} '";
        ui.preview_panel.size = 30;
      };
      # Replaces the built-in channel: fd's global ignore file lists `.git/`,
      # which hides the very directories this channel searches for.
      channels.git-repos = {
        metadata = {
          name = "git-repos";
          description = "Select from git repositories on this machine.";
          requirements = [
            "fd"
            "git"
          ];
        };
        source = {
          command = "fd -g .git -HL -t d -d 10 --prune --no-global-ignore-file ~ --exec dirname '{}'";
          display = "{split:/:-1}";
        };
        preview.command = "git -C '{}' log -n 200 --pretty=medium --all --graph --color";
        keybindings = {
          enter = "actions:cd";
          ctrl-e = "actions:edit";
        };
        actions = {
          cd = {
            description = "Open a new shell in the selected repository";
            command = "cd {} && $SHELL";
            mode = "execute";
          };
          edit = {
            description = "Open the repository in editor";
            command = "\${EDITOR:-vim} {}";
            shell = "bash";
            mode = "execute";
          };
        };
      };
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
    # keep-sorted end
  };

  # Television's built-in channels, pinned to the package version so they don't
  # depend on `tv update-channels` writing into the wiped home. recursive keeps
  # the directory writable-by-merge with channels declared in Nix, which
  # replace built-ins of the same name.
  xdg.configFile."television/cable" = {
    source = builtins.filterSource (
      path: _:
      !lib.elem (lib.removeSuffix ".toml" (baseNameOf path)) (
        unusedChannels ++ builtins.attrNames config.programs.television.channels
      )
    ) "${pkgs.television.src}/cable/unix";
    recursive = true;
  };
  # comma ships no completions. Complete the first token against command names
  # from the nix-index database (the set comma can actually run), and everything
  # after it as a nested command line so the wrapped command's own completions apply.
  xdg.configFile."fish/completions/,.fish".text = ''
    function __comma_complete_pkgs
      set -l token (commandline -ct)
      string length -q -- $token; or return
      # nix-locate's line already carries the providing package attr (field 1)
      # ahead of the store path (last field); surface it as the completion's
      # description column instead of discarding it.
      ${lib.getExe' pkgs.nix-index "nix-locate"} --regex --type x --type s "/bin/"$token"[^/]*\$" 2>/dev/null \
        | while read -l line
            set -l parts (string match -r '^(\S+)\s+\S+\s+\S+\s+(/nix/store/[a-z0-9]{32}-[^/]+/bin/[^/]+)$' -- $line)
            test (count $parts) -eq 3; or continue
            set -l bin (string replace -r '.*/' ''' -- $parts[3])
            set -l pkg (string replace -r '\.(out|bin|man|doc|dev|lib)$' ''' -- $parts[2])
            printf '%s\t%s\n' $bin $pkg
          end \
        | sort -u
    end

    complete -c , -n __fish_is_first_token -x -a '(__comma_complete_pkgs)'
    complete -c , -n 'not __fish_is_first_token' -x -a '(__fish_complete_subcommand)'
  '';
}
