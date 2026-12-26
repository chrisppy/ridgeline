{ config, ... }:
let
  inherit (config.flake.lib) mkDomain mkVHost;
  name = "gym";
  domain = mkDomain name;

  # openGym (github.com/DuarteSantos8/openGym), a self-hosted workout and
  # body-weight tracker, as its two upstream images: the Node API and the nginx
  # front end that serves the app and proxies /api to it. Bump both together;
  # the tags are the release versions without the "v".
  version = "1.4.7";
  apiPort = 3010; # zwave-js-ui has 3000
  webPort = 8090;
  dataDir = "/var/lib/opengym";
in
{
  flake.modules.nixos.opengym = {
    virtualisation.oci-containers = {
      backend = "podman";
      containers = {
        opengym-api = {
          image = "ghcr.io/duartesantos8/opengym-api:${version}";
          # Host networking, so the front end reaches the API on 127.0.0.1 with
          # no container DNS. Neither port is open in the firewall; Caddy is the
          # way in.
          extraOptions = [ "--network=host" ];
          environment = {
            PORT = toString apiPort;
            DATA_DIR = "/data";
            # Passkeys are bound to this hostname: changing it later
            # invalidates every passkey made on the old one.
            RP_ID = domain;
            RP_NAME = "openGym";
            ORIGIN = "https://${domain}";
            # Only nginx (on 127.0.0.1) talks to the API; trust its
            # X-Forwarded-For for the sign-in rate limits.
            TRUST_PROXY = "1";
            # The first profile made on this empty instance becomes its admin.
            # It's tailnet-only, so signup stays open; after making your own
            # profile, INVITE_ONLY = "1" would require invite codes.
            FIRST_USER_ADMIN = "1";
          };
          # Users, passkeys, workouts and the session secret, all as files:
          # this directory is everything to back up.
          volumes = [ "${dataDir}:/data" ];
        };

        opengym-web = {
          image = "ghcr.io/duartesantos8/opengym-web:${version}";
          dependsOn = [ "opengym-api" ];
          extraOptions = [ "--network=host" ];
          environment = {
            NGINX_PORT = toString webPort;
            BACKEND = "127.0.0.1";
            PORT = toString apiPort;
            # nginx wants a resolver for its variable proxy_pass; with an IP
            # address for BACKEND it never asks it anything.
            RESOLVER = "127.0.0.1";
            # Caddy, on the same host, is the only client; take the visitor's
            # address from the X-Forwarded-For it adds.
            REAL_IP_FROM = "127.0.0.1";
          };
        };
      };
    };

    systemd.tmpfiles.rules = [ "d ${dataDir} 0700 root root -" ];

    services.caddy.virtualHosts = mkVHost name webPort;
  };
}
