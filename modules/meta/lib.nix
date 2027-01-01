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
    caddyTls = ''
      tls {
        dns cloudflare {env.CLOUDFLARE_API_TOKEN}
        # Cloudflare's nameservers update within seconds; skip Caddy's own
        # propagation check (it gave false negatives) and let the CA validate.
        propagation_delay 60s
        propagation_timeout -1
      }
    '';

    # mkVHost "meals" 9000 => { "meals.palmerlife.online".extraConfig = ...; }
    mkVHost = name: port: {
      ${mkDomain name}.extraConfig = ''
        ${caddyTls}
        reverse_proxy 127.0.0.1:${toString port}
      '';
    };
  };
}
