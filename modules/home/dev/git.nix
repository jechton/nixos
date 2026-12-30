{
  lib,
  pkgs,
  displayName,
  gitEmail,
  ...
}:
{
  programs = {
    git = {
      enable = true;
      package = pkgs.gitFull;

      ignores = [
        ".env"
        ".direnv"

        "*~"
        "*.log"
        "*.sqlite"

        "dist/"
        "node_modules/"

        "**/.claude/settings.local.json"
      ];

      # Self-hosted Forgejo: use its no-reply address (needed for signature
      # verification there). Needs the remote to exist when git reads config.
      includes = [
        {
          condition = "hasconfig:remote.*.url:git@git.fluffle.party:*/**";
          contents.user.email = "jechton@noreply.git.fluffle.party";
        }
      ];

      settings = {
        user = {
          name = displayName;
          email = gitEmail;
          signingKey = "FAE8977D92FD44FEFEBC41F7A77C4232604E70B9"; # gitleaks:allow - this is public key
        };

        # keep-sorted start block=yes

        # lazygit's diff pane is too narrow for side-by-side; this feature is
        # opted into via `delta --features=lazygit` in the lazygit pager below.
        "delta \"lazygit\"" = {
          side-by-side = false;
          line-numbers = false;
          hyperlinks = false;
        };
        alias = {
          # keep-sorted start
          a = "add --all";
          aca = "!git add --all && git commit --amend";
          amend = "commit --amend --no-edit";
          b = "branch";
          c = "commit -m";
          cl = "clone";
          co = "checkout";
          d = "diff -w";
          f = "fetch";
          fixup = "commit --fixup";
          fp = "fetch --prune";
          # Delete local branches whose remote branch was deleted.
          gone = "!git fetch --prune && git branch -vv | awk '/: gone]/ {print $1}' | xargs -r git branch -D";
          l = "log";
          last = "log -1 --stat";
          ll = "log --graph --oneline --decorate";
          r = "rebase";
          rmf = "rm -f";
          rmr = "rm -r";
          rmrf = "rm -rf";
          s = "status";
          st = "stash";
          staged = "diff --cached";
          stc = "stash clear";
          stp = "stash pop";
          stw = "stash show";
          u = "reset --";
          undo = "reset --soft HEAD~1";
          unstage = "reset --";
          # keep-sorted end
        };
        branch = {
          autosetupmerge = "true";
          sort = "committerdate";
        };
        color.ui = "auto";
        column.ui = "auto";
        commit = {
          gpgSign = true;
          # show the diff in the commit message editor
          verbose = true;
        };
        core = {
          compression = 9;
          # built-in file watcher and untracked-file cache keep `git status` fast in big repos
          fsmonitor = true;
          preloadindex = true;
          untrackedCache = true;
          whitespace = "fix,-indent-with-non-tab,trailing-space,cr-at-eol";
          # explicit -F skips OpenSSH's strict default-config ownership check,
          # which misfires under VSCode's FHS sandbox: it maps root (the owner
          # of the home-manager-symlinked config in /nix/store) to nobody.
          sshCommand = "ssh -F ~/.ssh/config";
        };
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          # moved blocks that only changed indentation still count as moved
          colorMovedWS = "allow-indentation-change";
          mnemonicPrefix = true;
          renames = "copy";
          interHunkContext = 10;
        };
        fetch = {
          prune = true;
          writeCommitGraph = true;
        };
        help.autocorrect = "prompt";
        init.defaultBranch = "main";
        merge = {
          conflictstyle = "zdiff3";
          tool = "meld";
        };
        pull.rebase = true;
        push = {
          autoSetupRemote = true;
          default = "simple";
          followTags = true;
        };
        rebase = {
          autoSquash = true;
          autoStash = true;
          missingCommitsCheck = "warn";
          updateRefs = true;
        };
        rerere = {
          enabled = true;
          autoupdate = true;
        };
        status = {
          branch = true;
          showStash = true;
        };
        tag.sort = "version:refname";
        # prevent data corruption
        transfer.fsckObjects = true;
        #keep-sorted end
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      settings = {
        git_protocol = "ssh";
        prompt = "enabled";
      };
    };

    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        # A raw [delta] option can't be overridden by --features, so
        # side-by-side/line-numbers live in the "defaults" feature (activated
        # here) instead, letting the lazygit diff renderer below layer its own
        # feature on top for its narrower diff pane.
        navigate = true;
        # Delta falls back to $PAGER (bat), which adds a second frame and
        # line numbers around the diff and wraps it again.
        pager = "less";
        features = "defaults";
        defaults = {
          side-by-side = true;
          line-numbers = true;
        };
        interactive.keep-plus-minus-markers = false;
      };
    };

    mergiraf = {
      enable = true;
      enableGitIntegration = true;
    };

    lazygit = {
      enable = true;
      settings = {
        update.method = "never";
        disableStartupPopups = true;

        gui.nerdFontsVersion = "3";

        git =
          let
            logCmd = "git log --color=always";
          in
          {
            # https://github.com/jesseduffield/lazygit/blob/68f3bcf53b0e19da3f7b1aaee19718605e339e8c/docs/Custom_Pagers.md#delta
            # lazygit's diff pane is too narrow for side-by-side, so this
            # overrides it (and the line-numbers/hyperlinks clutter) via the
            # "lazygit" delta feature defined above instead of the global config.
            diffRenderers = lib.lists.singleton {
              command = lib.strings.escapeShellArgs [
                "delta"
                "--paging=never"
                "--features=defaults lazygit"
              ];
            };
            pagers = lib.lists.singleton {
              colorArg = "always";
              pager = "delta --paging=never --features=defaults lazygit";
            };
            branchLogs = [ { customLogCommand = "${logCmd} {{branchName}}"; } ];
            allBranchesLogs = [ { customLogCommand = "${logCmd} --all"; } ];

            overrideGpg = true;
          };
      };
    };
  };
  home.packages = [ pkgs.meld ];

  home.persistence."/persist".directories = [ ".config/gh" ];
}
