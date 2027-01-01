_: {
  flake.lib = rec {
    baseDomain = "palmerlife.online";

    # mkDomain "meals" => "meals.palmerlife.online"
    mkDomain = name: "${name}.${baseDomain}";

    # Caddy's certificate for a palmerlife.online name, by DNS challenge.
    # NixOS gets it (modules/features/acme.nix), one wildcard for them all.
    certName = baseDomain;

    # mkVHost "meals" 9000 => { "meals.palmerlife.online" = { ... }; }
    mkVHost = name: port: {
      ${mkDomain name} = {
        useACMEHost = certName;
        extraConfig = "reverse_proxy 127.0.0.1:${toString port}";
      };
    };
  };
}
