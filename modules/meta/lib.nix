{ inputs, ... }:
{
  flake.lib = rec {
    baseDomain = "palmerlife.online";

    # mkDomain "meals" => "meals.palmerlife.online"
    mkDomain = name: "${name}.${baseDomain}";

    # mkSecret "mealie" "secret_key" => a sops secret read from that key in
    # secrets/mealie.yaml. .sops.yaml says which hosts can decrypt the file.
    # The secret itself keeps its service's name (mealie_secret_key), as they
    # all share /run/secrets.
    mkSecret = file: key: {
      sopsFile = inputs.self + "/secrets/${file}.yaml";
      inherit key;
    };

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
