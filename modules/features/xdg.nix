_: {
  # The standard XDG user dirs (~/Desktop, ~/Documents, ~/Downloads, ...),
  # from xdg-user-dirs' own defaults. The user unit runs
  # xdg-user-dirs-update at login, which writes ~/.config/user-dirs.dirs and
  # creates any missing folders.
  flake.modules.nixos.base =
    { lib, pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.xdg-user-dirs ];

      systemd.user.services.xdg-user-dirs = {
        description = "Create the XDG user dirs";
        wantedBy = [ "default.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = lib.getExe' pkgs.xdg-user-dirs "xdg-user-dirs-update";
        };
      };
    };
}
