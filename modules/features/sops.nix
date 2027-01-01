{ inputs, ... }:
{
  flake.modules = {
    nixos.base =
      { config, pkgs, ... }:
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        environment.systemPackages = with pkgs; [
          age
          age-plugin-yubikey
          (sops.withAgePlugins (p: [ p.age-plugin-yubikey ]))
          ssh-to-age
        ];

        # Each secret names its own file (flake.lib.mkSecret); there is no
        # default, so one that doesn't fails to evaluate.
        #
        # The host's key is root-only, so programs running as the owner can't
        # read it. It has to be on a filesystem mounted before activation: on
        # an ephemeral root that's /persist, as /var/lib starts out empty.
        sops.age.keyFile =
          if config.fileSystems ? "/persist" then
            "/persist/var/lib/sops-nix/key.txt"
          else
            "/var/lib/sops-nix/key.txt";
      };
  };
}
