{
  config,
  lib,
  ...
}:
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    # Installs localsend and opens its firewall port (53317 TCP/UDP).
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
