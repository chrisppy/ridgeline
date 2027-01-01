_: {
  flake.modules.nixos.caddy =
    {
      config,
      ...
    }:
    {
      sops.secrets.cloudflare-api-token = { };

      services.caddy.enable = true;

      networking.firewall.allowedTCPPorts = [
        80
        443
      ];

      # The certificate itself is in acme.nix.
      security.acme.defaults.environmentFile = config.sops.secrets.cloudflare-api-token.path;
    };
}
