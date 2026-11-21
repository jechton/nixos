# Options the shared modules read or set. The Pi has no impermanence and no
# burrow profiles, so declare them as inert: persistence lists are accepted
# and ignored, and the vm profile is always off.
{ lib, ... }:
{
  options = {
    burrow.profiles.vm.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      readOnly = true;
    };
    home.persistence = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            directories = lib.mkOption {
              type = lib.types.listOf lib.types.raw;
              default = [ ];
            };
            files = lib.mkOption {
              type = lib.types.listOf lib.types.raw;
              default = [ ];
            };
          };
        }
      );
      default = { };
    };
  };
}
