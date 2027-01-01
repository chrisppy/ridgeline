{ config, ... }:
let
  inherit (config.flake.meta) owner;
  inherit (config.flake.lib) sopsFile;
in
{
  flake = {
    meta.owner = {
      email = "chris@red-oxide.org";
      name = "Chris Palmer";
      username = "chrisppy";
    };

    modules = {
      nixos.base =
        { config, lib, ... }:
        {
          # Passwords are declarative: /etc/shadow comes from here on every
          # switch, so `passwd` can't drift from the config. The hash is a
          # sops secret, decrypted before users are set up. (The ISO, which
          # has no sops key, opts out in modules/hosts/iso/host.nix.)
          sops.secrets.user_password_hash = {
            sopsFile = sopsFile "common/user.yaml";
            neededForUsers = true;
          };
          users.mutableUsers = false;

          users.users.${owner.username} = {
            isNormalUser = true;
            # mkIf, because the module system looks at a definition even when
            # an override wins: the ISO drops the secret, and a bare
            # `.path` would fail to evaluate there.
            hashedPasswordFile = lib.mkIf (
              config.sops.secrets ? user_password_hash
            ) config.sops.secrets.user_password_hash.path;
            extraGroups = [
              "input"
              "networkmanager"
              "render"
              "video"
            ];
          };

          nix.settings.trusted-users = [ owner.username ];
        };
    };
  };
}
