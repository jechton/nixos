# Spell checking in English, with programming words added. Project words go in
# editing/spell-words.txt.
{ pkgs, ... }:
let
  # Spell file named "programming", built from the cspell word lists plus the
  # project words (one per line, "#" comments). nvf's own extraSpellWords is
  # not used: its builder runs nvim -Es with an unwritable HOME and exits 1 on
  # neovim 0.13.
  programmingWords = pkgs.runCommandLocal "nvim-spell-programming" { } ''
    cd ${pkgs.cspell}/lib/node_modules/cspell/node_modules/@cspell
    # mkspell takes single words: drop comments, phrases and affix markers.
    # Each word is added in lowercase too: "SHA256" alone rejects "sha256".
    for dict in bash css docker filetypes git html lua node npm python shell software-terms typescript; do
      find "dict-$dict" -name '*.txt' -exec cat {} +
      find "dict-$dict" -name '*.txt.gz' -exec zcat {} +
    done | grep -E '^[A-Za-z][A-Za-z0-9]*$' | sed 'p;s/.*/\L&/' | sort -u > "$TMPDIR/words"
    cat ${./spell-words.txt} >> "$TMPDIR/words"
    mkdir -p $out/spell
    ${pkgs.neovim-unwrapped}/bin/nvim --headless --clean \
      -c "mkspell $out/spell/programming $TMPDIR/words" -c 'qa!'
    test -s $out/spell/programming.utf-8.spl
  '';
in
{
  programs.nvf.settings.vim = {
    spellcheck = {
      enable = true;
      # Generated or name-only files. toggleterm is the nvf default.
      ignoredFiletypes = [
        "gitignore"
        "gomod"
        "gosum"
        "toggleterm"
      ];
      languages = [
        "en"
        "programming"
      ];
    };
    additionalRuntimePaths = [ programmingWords.outPath ];
  };
}
