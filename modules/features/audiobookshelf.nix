{ config, ... }:
let
  inherit (config.flake.lib) mkVHost;
in
{
  flake.modules.nixos.audiobookshelf =
    { config, unstable, ... }:
    {
      services = {
        audiobookshelf = {
          enable = true;
          package = unstable.audiobookshelf;
          host = "127.0.0.1";
          port = 13378;
        };
        caddy.virtualHosts = mkVHost "books" config.services.audiobookshelf.port;
      };

      # The module runs it with no sandbox.
      systemd.services.audiobookshelf.serviceConfig = {
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        # Not "strict": libraries are chosen in its web UI, so their folders
        # can't be listed here, and it writes covers and metadata to them.
        ProtectSystem = "full";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [ "@system-service" ];
      };
    };
}
