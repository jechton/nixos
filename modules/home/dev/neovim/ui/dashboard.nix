{ lib, pkgs, ... }:
let
  startify = "require('alpha.themes.startify')";
  button =
    key: text: cmd:
    lib.generators.mkLuaInline "${startify}.button('${key}', '${text}', '${cmd}')";
  # Banner text, drawn by figlet at build time. Trailing blank lines are dropped.
  mkHeader =
    font:
    pkgs.runCommand "dashboard-header-${font}" { } ''
      ${pkgs.figlet}/bin/figlet -f ${font} -w 200 neovim | sed 's/ *$//; /^$/d' > $out
    '';
  fonts = [
    "fraktur"
    "kban"
    "poison"
    "roman"
  ];
  # One banner is picked at random each time nvim starts.
  headerChoices = lib.concatMapStringsSep ", " (f: "vim.fn.readfile('${mkHeader f}')") fonts;
  # The banner picked at startup. The layout and the margin both need it, and
  # either may run first, so the pick is stored in vim.g on first use.
  headerLines = ''
    (function()
      vim.g.dashboard_header = vim.g.dashboard_header or (vim.uv.hrtime() % ${toString (builtins.length fonts)} + 1)
      return ({ ${headerChoices} })[vim.g.dashboard_header]
    end)()
  '';
in
{
  # Start screen: the startify theme's layout (recent files) plus session and
  # project buttons. nvf cannot combine `theme` with `layout`, so the theme's
  # pieces are rebuilt here.
  programs.nvf.settings.vim.dashboard.alpha = {
    enable = true;
    theme = null; # the layout below replaces it
    layout = [
      {
        type = "padding";
        val = 1;
      }
      (lib.generators.mkLuaInline "{ type = 'text', val = ${headerLines}, opts = { hl = 'Type', position = 'center' } }")
      {
        type = "padding";
        val = 2;
      }
      {
        type = "group";
        val = [
          (button "f" "Find file" "<cmd>FzfLua files<cr>")
          (button "g" "Search text" "<cmd>FzfLua live_grep<cr>")
          (button "t" "File tree" "<cmd>Neotree toggle<cr>")
          (button "e" "New file" "<cmd>ene<cr>")
        ];
      }
      {
        type = "padding";
        val = 1;
      }
      {
        type = "group";
        val = [
          (button "s" "Restore session" "<cmd>lua require(\"persisted\").load()<cr>")
          (button "S" "Pick session" "<cmd>lua require(\"persisted\").select()<cr>")
          (button "p" "Projects" "<cmd>Projects<cr>")
        ];
      }
      # Recent files in this project, then from anywhere.
      (lib.generators.mkLuaInline ''
        {
          type = "group",
          val = function()
            return { ${startify}.section.mru_cwd, ${startify}.section.mru }
          end,
        }
      '')
      {
        type = "padding";
        val = 1;
      }
      {
        type = "group";
        val = [ (button "q" "Quit" "<cmd>q<cr>") ];
      }
    ];
    # Everything but the banner is left-aligned behind one shared margin. It
    # centers a block as wide as the banner, so items keep their alignment.
    # lazy: computed once at startup, so resizing the window does not recenter.
    opts.margin = lib.generators.mkLuaInline ''
      (function()
        local width = 0
        for _, line in ipairs(${headerLines}) do
          width = math.max(width, vim.fn.strdisplaywidth(line))
        end
        return math.max(3, math.floor((vim.o.columns - width) / 2))
      end)()
    '';
  };
}
