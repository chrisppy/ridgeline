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
    };
}
