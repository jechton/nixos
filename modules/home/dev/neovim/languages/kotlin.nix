{ lib, pkgs, ... }:
let
  # The version the projects' Gradle plugin runs. Newer releases reformat them.
  ktlint = pkgs.ktlint.overrideAttrs {
    version = "1.0.1";
    src = pkgs.fetchurl {
      url = "https://github.com/pinterest/ktlint/releases/download/1.0.1/ktlint";
      hash = "sha256-SsK6SF0wo9m3dZM0cSKCqg7R8dnef3EBy/rM3VkuZ9Y=";
      executable = true;
    };
  };
in
{
  programs.nvf.settings.vim = {
    languages.kotlin.enable = true;
    diagnostics.nvim-lint.linters.ktlint.cmd = lib.mkForce (lib.getExe ktlint);
    # nvf has no Kotlin formatter option.
    formatter.conform-nvim.setupOpts = {
      formatters.ktlint.command = lib.getExe ktlint;
      formatters_by_ft.kotlin = [ "ktlint" ];
    };
  };
}
