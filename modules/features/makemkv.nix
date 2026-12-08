{ config, ... }:
{
  flake.modules.nixos.media =
    { unstable, ... }:
    {
      # MakeMKV deletes old releases from its server, so stable's version stops
      # building as soon as a new one ships; unstable tracks the current release.
      environment.systemPackages = [
        unstable.makemkv
      ];

      # MakeMKV talks to drives through the SCSI generic devices (/dev/sg*),
      # not /dev/sr*. NixOS doesn't load `sg` on its own, and its devices
      # belong to the cdrom group, so without both MakeMKV finds no drive
      # (USB drives included).
      boot.kernelModules = [ "sg" ];
      users.users.${config.flake.meta.owner.username}.extraGroups = [ "cdrom" ];
    };
}
