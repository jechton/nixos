{
  programs.nvf.settings.vim = {
    languages.docker.enable = true;
    # hadolint (the only provider) fails to build: spdx rejects the Cabal-syntax in GHC 9.12.
    # Re-enable once nixpkgs fixes it. docker-language-server still reports Dockerfile issues.
    languages.docker.extraDiagnostics.types = [ ];
  };
}
