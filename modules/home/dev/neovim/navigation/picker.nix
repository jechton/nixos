# Fuzzy finder for files, text, git and symbols, under <leader>f.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    # Fuzzy finder under <leader>f. nvf binds no keys for it, so they are set here.
    fzf-lua.enable = true;

    keymaps =
      let
        fzf =
          key: cmd: desc:
          mkKeymap "n" key "<cmd>FzfLua ${cmd}<cr>" { inherit desc; };
      in
      [
        (fzf "<leader>fb" "buffers" "Buffers")
        (fzf "<leader>fd" "diagnostics_workspace" "Diagnostics")
        (fzf "<leader>ff" "files" "Files")
        (fzf "<leader>fg" "live_grep" "Search text")
        (fzf "<leader>fh" "helptags" "Help")
        (fzf "<leader>fk" "keymaps" "Keymaps")
        (fzf "<leader>fo" "oldfiles" "Recent files")
        (fzf "<leader>fr" "resume" "Reopen last search")
        (fzf "<leader>fvb" "git_branches" "Branches")
        (fzf "<leader>fvc" "git_commits" "Commits")
        (fzf "<leader>fvf" "git_files" "Git files")
        (fzf "<leader>fvs" "git_status" "Changed files")
        (fzf "<leader>flr" "lsp_references" "References")
        (fzf "<leader>flsd" "lsp_document_symbols" "Document symbols")
        (fzf "<leader>flsw" "lsp_workspace_symbols" "Workspace symbols")
      ];
  };
}
