{ inputs, ... }: {
  perSystem =
    {
      pkgs,
      config,
      system,
      ...
    }:
    let
      # Runs a command in its own cgroup so a runaway eval is throttled, then
      # killed alone, before the kernel OOM killer picks a victim system-wide.
      memcap = "systemd-run --user --scope --quiet -p MemoryHigh=8G -p MemoryMax=10G";
    in
    {
      devshells.default = {
        motd = "";

        env = [
          {
            # The gh token lifts GitHub's anonymous API rate limit for flake fetches.
            name = "NIX_CONFIG";
            eval = ''
              "extra-experimental-features = nix-command flakes
              access-tokens = github.com=$(gh auth token 2>/dev/null)"
            '';
          }
          {
            # Lets `nix fmt`/`nix flake check`/`nh` resolve the flake regardless of cwd.
            name = "NH_FLAKE";
            eval = "$PRJ_ROOT";
          }
        ];

        packages = [
          # keep-sorted start
          inputs.agenix.packages.${system}.default
          pkgs.jq
          pkgs.mkpasswd
          pkgs.nix-output-monitor
          #keep-sorted end
        ]
        ++ builtins.attrValues config.treefmt.build.programs;

        devshell.startup.pre-commit.text = config.pre-commit.installationScript;

        commands = [
          {
            name = "check";
            category = "sanity";
            help = "Format, verify flake evaluation";
            command = "nix fmt \"$PRJ_ROOT\" && ${memcap} nix flake check --no-build \"$PRJ_ROOT\"";
          }
          {
            name = "os-test";
            category = "system";
            help = "Dry-test the system configuration with nh";
            command = "${memcap} nh os test -d always \"$@\"";
          }
          {
            name = "plugin-test";
            category = "system";
            help = "Dry-test with the local noctalia-plugins working tree (no commit/lock)";
            command = "${memcap} nh os test -d always --override-input noctalia-plugins \"$HOME/Projects/noctalia-plugins\" \"$@\"";
          }
          {
            name = "sw";
            category = "system";
            help = "Build and apply system configurations with nh";
            command = "${memcap} nh os switch -d always \"$@\"";
          }
          {
            name = "update";
            category = "system";
            help = "Update flake inputs (all, named, or -p to pick interactively) and switch";
            command = ''
              if [ "''${1:-}" = "-p" ]; then
                shift
                inputs="$(nix flake metadata --json --flake "$PRJ_ROOT" | jq -r '.locks.nodes.root.inputs | keys[]' | sort)"
                picked="$(printf '%s\n' "$inputs" | fzf --multi --header 'tab to pick inputs to update, enter to confirm')"
                [ -n "$picked" ] || { echo "no inputs selected"; exit 0; }
                set -- $picked
              fi
              echo -e "Updating flake...\n"
              set -o pipefail
              nix flake update --flake "$PRJ_ROOT" --log-format internal-json -v "$@" 2>&1 | nom --json || exit 1
              git -C "$PRJ_ROOT" add "$PRJ_ROOT/flake.lock"
              if [ "$#" -gt 0 ]; then
                git -C "$PRJ_ROOT" commit -m "chore: update $*"
              else
                git -C "$PRJ_ROOT" commit -m "chore: update inputs"
              fi
              ${memcap} nh os switch -d always
            '';
          }
          {
            name = "check-updates";
            category = "system";
            help = "List flake inputs that have newer revisions, without touching flake.lock";
            command = ''
              new="$(mktemp)"
              trap 'rm -f "$new"' EXIT
              nix flake update --flake "$PRJ_ROOT" --output-lock-file "$new" 2>/dev/null
              # Top-level inputs only; transitive duplicates (nixpkgs_3, ...) are skipped.
              jq -r --slurpfile new "$new" '
                def date: if type == "number" then strftime("%Y-%m-%d") else "?" end;
                .nodes as $old
                | ($old.root.inputs | to_entries[] | select(.value | type == "string")) as $in
                | select($old[$in.value].locked.rev != $new[0].nodes[$in.value].locked.rev)
                | $old[$in.value].locked as $a
                | $new[0].nodes[$in.value].locked as $b
                | "\($in.key)\t\($a.rev[0:7]) (\($a.lastModified | date)) -> \($b.rev[0:7]) (\($b.lastModified | date))"
              ' "$PRJ_ROOT/flake.lock" | column -t
            '';
          }
          {
            name = "gc";
            category = "maintenance";
            help = "Garbage collect system profile and optimize nix-store, keeping each direnv project's current environment";
            command = "nh clean all -k 4 --keep-one --optimise \"$@\"";
          }
          {
            name = "nvim-docs";
            category = "tools";
            help = "Regenerate the Neovim reference (modules/home/dev/neovim/README.md)";
            command = ''
              nvim="$(${memcap} nix build --no-link --print-out-paths "$PRJ_ROOT#nixosConfigurations.floptop.config.home-manager.users.jeremiah.programs.nvf.finalPackage")" || exit 1
              tmp="$(mktemp -d)"
              trap 'rm -rf "$tmp"' EXIT
              cd "$tmp" || exit 1
              # Throwaway state, so the run leaves no history or sessions behind.
              DOCS_SRC="$PRJ_ROOT/modules/home/dev/neovim" XDG_DATA_HOME="$tmp" XDG_STATE_HOME="$tmp" XDG_CACHE_HOME="$tmp" \
                timeout 60 "$nvim/bin/nvim" --headless -i NONE -c "luafile $PRJ_ROOT/parts/nvim-docs.lua"
            '';
          }
          {
            name = "hash-url";
            category = "tools";
            help = "Prefetch a URL and print its SRI sha256 hash";
            command = "nix-prefetch-url \"$@\" | xargs nix hash convert --hash-algo sha256";
          }
          {
            name = "secret";
            category = "tools";
            help = "Manage agenix secrets: secret <list|edit|show|rekey|wallpapers> [name|dir] (omit name on edit/show to pick interactively)";
            command = ''
              set +u
              cd "$PRJ_ROOT/secrets" || exit 1
              keyfile=/persist/age/key.txt
              action="''${1:-list}"
              name="''${2%.age}"
              file="$name.age"

              # The age identity is root-owned; stage it in a tmpfs scratch file
              # for one agenix call. $tmpkey stays empty for actions that skip it.
              tmpkey=""
              cleanup() { [ -n "$tmpkey" ] && rm -f "$tmpkey"; }
              trap cleanup EXIT
              stage_key() {
                tmpkey="$(mktemp -p "''${XDG_RUNTIME_DIR:-/tmp}")"
                sudo cat "$keyfile" > "$tmpkey"
              }
              pick_secret() {
                grep -oE '"[A-Za-z0-9_-]+\.age"' agenix-rules.nix | tr -d '"' | sed 's/\.age$//' | sort -u \
                  | fzf --header "pick a secret to $1"
              }

              case "$action" in
                list)
                  declared="$(grep -oE '"[A-Za-z0-9_-]+\.age"' agenix-rules.nix | tr -d '"' | sort -u)"
                  echo "declared in agenix-rules.nix:"
                  for f in $declared; do
                    if [ -e "$f" ]; then
                      echo "  $f"
                    else
                      echo "  $f  (no file: run 'secret edit ''${f%.age}')"
                    fi
                  done
                  for f in *.age; do
                    [ -e "$f" ] || continue
                    case "$declared" in
                      *"$f"*) ;;
                      *) echo "  $f  (not declared in agenix-rules.nix)" ;;
                    esac
                  done
                  ;;
                edit)
                  if [ -z "$name" ]; then
                    name="$(pick_secret edit)"
                    [ -n "$name" ] || { echo "no secret selected" >&2; exit 1; }
                    file="$name.age"
                  fi
                  if [ -s "$file" ]; then
                    stage_key
                    agenix -e "$file" -i "$tmpkey"
                  else
                    # A new secret only needs the recipient public keys.
                    agenix -e "$file"
                  fi
                  ;;
                show)
                  if [ -z "$name" ]; then
                    name="$(pick_secret show)"
                    [ -n "$name" ] || { echo "no secret selected" >&2; exit 1; }
                    file="$name.age"
                  fi
                  stage_key
                  agenix -d "$file" -i "$tmpkey"
                  ;;
                rekey)
                  stage_key
                  agenix -r -i "$tmpkey"
                  ;;
                wallpapers)
                  # Edit wallpapers.tar.age in place: decrypt to a scratch
                  # dir, open a shell there to add/remove images, re-pack on exit
                  # if anything changed. No persistent plaintext copy to drift.
                  work="$(mktemp -d -p "''${XDG_RUNTIME_DIR:-/tmp}")"
                  cleanup() { [ -n "$tmpkey" ] && rm -f "$tmpkey"; rm -rf "$work"; }
                  if [ -s wallpapers.tar.age ]; then
                    stage_key
                    agenix -d wallpapers.tar.age -i "$tmpkey" | tar -C "$work" -xf -
                  fi
                  digest() { ( cd "$work" && find . -type f -exec sha256sum {} + | sort | sha256sum ); }
                  before="$(digest)"
                  echo "extracted to $work — add/remove images, then exit the shell to re-pack"
                  ( cd "$work" && exec "$SHELL" )
                  if [ "$before" = "$(digest)" ]; then
                    echo "no changes, archive untouched"
                  else
                    archive="$(mktemp -p "''${XDG_RUNTIME_DIR:-/tmp}")"
                    tar -C "$work" -cf "$archive" .
                    [ -n "$tmpkey" ] || stage_key
                    EDITOR="cp $archive" agenix -e wallpapers.tar.age -i "$tmpkey"
                    rm -f "$archive"
                    echo "re-packed $(find "$work" -type f | wc -l) files"
                  fi
                  ;;
                *)
                  echo "usage: secret <list|edit|show|rekey|wallpapers> [name|dir]" >&2
                  exit 1
                  ;;
              esac
            '';
          }
        ];
      };
    };
}
