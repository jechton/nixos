{
  config,
  inputs,
  lib,
  osConfig ? null,
  ...
}:
let
  # git+file skips untracked files and the git sockets a plain path would copy.
  flake = ''(builtins.getFlake "git+file:///etc/nixos")'';
  host = "${flake}.nixosConfigurations.${osConfig.networking.hostName}";
in
{
  programs.nvf.settings.vim = {
    languages.nix = {
      enable = true;
      format = {
        type = [ "nixfmt" ];
      };
      extraDiagnostics = {
        types = [
          "statix"
          "deadnix"
        ];
      };
      lsp.servers = [ "nixd" ];
    };
    # nvf passes the editor shiftwidth as --indent, which overrides nixfmt style.
    formatter.conform-nvim.setupOpts.formatters.nixfmt.args = lib.mkForce [ "-" ];

    # <leader>ns turns `a.b.c = x;` into `a.b = { c = x; };`, splitting at the
    # first dot at or after the cursor.
    autocmds = [
      {
        event = [ "FileType" ];
        pattern = [ "nix" ];
        desc = "Map the Nix attribute split";
        callback = lib.generators.mkLuaInline ''
          function(event)
            vim.keymap.set("n", "<leader>ns", function()
              local line = vim.api.nvim_get_current_line()
              local row, col = unpack(vim.api.nvim_win_get_cursor(0))
              -- lazy: one-line bindings only, and a dot inside a quoted name
              -- counts. Use treesitter if either gets in the way.
              local path = line:match("^[^=]*")
              local dot = path:find(".", col + 1, true) or path:match(".*()%.")
              if not dot or not line:match("=.*;%s*$") then
                return vim.notify("No one-line attribute path to split", vim.log.levels.WARN)
              end
              local indent = line:match("^%s*")
              vim.api.nvim_buf_set_lines(0, row - 1, row, true, {
                line:sub(1, dot - 1) .. " = {",
                indent .. "  " .. line:sub(dot + 1),
                indent .. "};",
              })
              -- Land on the new inner line, ready to split again.
              vim.api.nvim_win_set_cursor(0, { row + 1, #indent + 2 })
            end, { buffer = event.buf, desc = "Split Nix attribute path" })
            -- Group name for the popup, in Nix buffers only.
            require("which-key").add({ { "<leader>n", group = "Nix", buffer = event.buf } })
          end
        '';
      }
    ];

    # Option sets nixd completes from.
    lsp.servers.nixd.settings.nixd = {
      nixpkgs.expr = "import ${inputs.nixpkgs} { }";
      # The Pi has no NixOS config (osConfig is null) to complete from.
      options = lib.optionalAttrs (osConfig != null) {
        nixos.expr = "${host}.options";
        # Includes modules imported by the user, such as nvf.
        home-manager.expr = "${host}.options.home-manager.users.valueMeta.attrs.${config.home.username}.configuration.options";
      };
    };
  };
}
