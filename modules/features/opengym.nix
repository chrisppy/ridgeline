{ config, inputs, ... }:
let
  inherit (config.flake.lib) caddyTls mkDomain;
  domain = mkDomain "gym";
in
{
  # openGym (github.com/DuarteSantos8/openGym), a self-hosted workout and
  # body-weight tracker, natively with its own NixOS module (contrib/nix). It
  # is imported straight from the pinned source rather than through its flake,
  # so it builds with our nixpkgs instead of its 26.05 and flake-utils.
  flake.modules.nixos.opengym =
    { config, ... }:
    let
      cfg = config.services.opengym;
    in
    {
      imports = [ "${inputs.opengym}/contrib/nix/opengym.nix" ];

      services.opengym = {
        enable = true;
        apiPort = 3010; # zwave-js-ui has 3000
        # Passkeys are bound to this hostname: changing it later invalidates
        # every passkey made on the old one.
        rpId = domain;
        origin = "https://${domain}";
        # A profile is the only way in; guest mode keeps everything in the
        # browser, out of the server and its backups.
        allowGuest = false;
        environment = {
          # The first profile made on this empty instance becomes its admin.
          # It's tailnet-only, so signup stays open; inviteOnly = true would
          # require invite codes from the admin dashboard.
          FIRST_USER_ADMIN = "1";
          # Only Caddy, on this host, talks to the API; trust the
          # X-Forwarded-For it adds for the sign-in rate limits.
          TRUST_PROXY = "1";
        };
        # Users, passkeys, workouts and the session secret are all files in
        # cfg.dataDir (/var/lib/opengym): that directory is everything to back
        # up.
      };

      # The module serves no HTTP itself: the built app and its exercise media
      # are a store path, and /api goes to the API. One origin, for passkeys.
      services.caddy.virtualHosts.${domain}.extraConfig = ''
        ${caddyTls}
        encode zstd gzip
        handle /api/* {
          reverse_proxy 127.0.0.1:${toString cfg.apiPort}
        }
        handle {
          root * ${cfg.web.root}
          try_files {path} /index.html
          file_server
        }
      '';
    };
}
