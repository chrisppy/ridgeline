{
  config,
  inputs,
  ...
}:
let
  inherit (config.flake.meta.owner) username;
  defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
  keyFile = "/home/${username}/.config/sops/age/keys.txt";
in
{
  flake.modules = {
    nixos.base =
      { pkgs, ... }:
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        environment.systemPackages = with pkgs; [
          age
          age-plugin-yubikey
          # The YubiKey's recipient is an age1tag1 one, for which sops looks
          # for a plugin of this name.
          (runCommand "age-plugin-tag" { } ''
            mkdir -p $out/bin
            ln -s ${age-plugin-yubikey}/bin/age-plugin-yubikey $out/bin/age-plugin-tag
          '')
          sops
          ssh-to-age
        ];

        sops = {
          inherit defaultSopsFile;
          age = {
            inherit keyFile;
          };
        };
      };
  };
}
