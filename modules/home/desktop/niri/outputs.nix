{ config, lib, ... }:
{
  # External monitor sits above the laptop panel (both 1920 wide, so x aligns).
  # Output names are specific to floptop's hardware, so laptop profile only.
  wayland.windowManager.niri.settings._children = lib.mkIf config.burrow.profiles.laptop.enable [
    {
      output = {
        _args = [ "eDP-1" ];
        position._props = {
          x = 0;
          y = 0;
        };
      };
    }
    {
      output = {
        _args = [ "HDMI-A-1" ];
        position._props = {
          x = 0;
          y = -1080;
        };
      };
    }
  ];
}
