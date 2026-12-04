# Two file browsers: "-" edits a folder as text, <leader>e opens a tree. Renames
# update imports.
{ lib, mkKeymap, ... }:
let

  # Tells language servers about a rename or move, so they update imports. Oil
  # does this for its own renames, and its helper is reused for the tree.
  tellServers =
    method: events:
    map (event: {
      inherit event;
      handler = lib.generators.mkLuaInline ''
        function(args)
          require("oil.lsp.workspace").${method}({ [args.source] = args.destination })
        end
      '';
    }) events;
in
{
  programs.nvf.settings.vim = {
    # Folders as editable text. Opens in place of a directory.
    utility.oil-nvim.enable = true;

    # Tree in a sidebar.
    filetree.neo-tree = {
      enable = true;
      setupOpts = {
        filesystem.hijack_netrw_behavior = "disabled"; # oil's job
        # Import edits land in unsaved buffers: :wa writes them.
        event_handlers =
          tellServers "will_rename_files" [
            "before_file_rename"
            "before_file_move"
          ]
          ++ tellServers "did_rename_files" [
            "file_renamed"
            "file_moved"
          ];
      };
    };

    keymaps = [
      (mkKeymap "n" "-" "<cmd>Oil<CR>" { desc = "Open parent folder"; })
      (mkKeymap "n" "<leader>e" "<cmd>Neotree toggle reveal<CR>" { desc = "File tree"; })
    ];
  };
}
