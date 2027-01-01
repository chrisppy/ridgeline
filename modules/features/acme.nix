{ config, ... }:
let
  inherit (config.flake.lib) certName;
  inherit (config.flake.meta.owner) email;
in
{
  # NixOS orders Caddy's certificate. Caddy would need a plugin to do it: a
  # build of Caddy of our own, with a hash to update for every release. Caddy
  # is reloaded when it's renewed, and never sees the Cloudflare token.
  flake.modules.nixos.caddy =
    { lib, ... }:
    {
      security.acme = {
        acceptTerms = true;
        defaults = { inherit email; };
        certs.${certName} = {
          domain = "*.${certName}";
          dnsProvider = "cloudflare";
          # Not the router, which has its own answers for these names.
          dnsResolver = "1.1.1.1:53";
          # Cloudflare's nameservers update within seconds. Wait rather than
          # check, which gave false negatives with Caddy, and let the CA
          # validate.
          extraLegoFlags = [
            "--dns.propagation.wait"
            "60s"
          ];
        };
      };

      # The secret (caddy.nix) is in the form Caddy's plugin wanted; lego has
      # its own name for it.
      systemd.services."acme-order-renew-${certName}".script = lib.mkBefore ''
        export CLOUDFLARE_DNS_API_TOKEN="$CLOUDFLARE_API_TOKEN"
      '';
    };
}
