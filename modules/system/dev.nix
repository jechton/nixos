{ lib, config, ... }:
{
  virtualisation.docker = lib.mkIf (!config.burrow.profiles.vm.enable) {
    enable = true;
    autoPrune.enable = true;
    # start on the first `docker` call through the socket instead of at boot
    enableOnBoot = false;
    # container logs grow forever by default, and /var/lib persists
    daemon.settings = {
      log-driver = "json-file";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };
}
