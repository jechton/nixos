# `dup`: pick outdated containers from the MOTD image cache and pull + recreate
# them. Docker itself comes from Debian, so only fzf is supplied here.
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "dup";
      runtimeInputs = [
        pkgs.fzf
      ];
      text = ''
        # Usage: dup [name...]. No args opens an fzf picker (tab selects, ctrl-a selects all).
        cache=/var/cache/motd-images.tsv
        [ -r "$cache" ] || { echo "no cache at $cache" >&2; exit 1; }

        if [ $# -gt 0 ]; then
          picks=("$@")
        else
          # Skip containers recreated since the cache was written (already updated).
          checked=$(stat -c %Y "$cache")
          mapfile -t picks < <(
            while IFS=$'\t' read -r name cur new _; do
              created=$(docker inspect -f '{{.Created}}' "$name") || continue
              [ "$(date -d "$created" +%s)" -le "$checked" ] && printf '%-38s %s -> %s\n' "$name" "$cur" "$new"
            done < "$cache" |
              fzf --multi --bind 'ctrl-a:select-all' --header 'tab: select, ctrl-a: all, enter: update' |
              awk '{print $1}'
          )
        fi
        [ ''${#picks[@]} -gt 0 ] || { echo "nothing selected"; exit 0; }

        for name in "''${picks[@]}"; do
          # Compose labels give each container's service and project files.
          read -r svc files < <(docker inspect "$name" --format \
            '{{index .Config.Labels "com.docker.compose.service"}} {{index .Config.Labels "com.docker.compose.project.config_files"}}')
          args=()
          IFS=, read -ra fs <<<"$files"
          for f in "''${fs[@]}"; do args+=(-f "$f"); done
          echo "== $name ($svc)"
          docker compose "''${args[@]}" pull "$svc"
          docker compose "''${args[@]}" up -d "$svc"
        done
        docker image prune -f >/dev/null
        # The MOTD hides recreated containers itself; Glance updates at the daily check.
        echo "done."
      '';
    })
  ];
}
