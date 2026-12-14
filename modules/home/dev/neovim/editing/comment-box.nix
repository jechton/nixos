# Boxed comments, titled lines and divider lines, in the file's own comment
# style. Works on the current line or a visual selection. <leader>k:
# b box, c centered box, t titled line, l plain line.
{ mkKeymap, pkgs, ... }:
{
  programs.nvf.settings.vim = {
    extraPlugins.comment-box.package = pkgs.vimPlugins.comment-box-nvim;

    keymaps =
      let
        mk =
          key: cmd: desc:
          mkKeymap [ "n" "x" ] "<leader>k${key}" "<cmd>${cmd}<cr>" { desc = "${desc} [comment-box]"; };
      in
      [
        (mk "b" "CBllbox" "Boxed comment")
        (mk "c" "CBccbox" "Centered boxed comment")
        (mk "l" "CBline" "Divider line")
        (mk "t" "CBllline" "Titled line")
      ];

    binds.whichKey.register."<leader>k" = "Comment box";
  };
}
