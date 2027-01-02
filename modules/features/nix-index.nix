{ inputs, ... }:
{
  # Typing a command that isn't installed says which package has it, in
  # bash, brush and fish, and `, <command>` runs it from nixpkgs without
  # installing it (comma). The index comes prebuilt from
  # nix-index-database, updated weekly there, so no host builds it. NixOS's
  # own command-not-found needs a channel, which flakes don't have, so it
  # stays off.
  flake.modules.nixos.base = {
    imports = [ inputs.nix-index-database.nixosModules.nix-index ];

    programs = {
      command-not-found.enable = false;
      nix-index.enable = true;
      nix-index-database.comma.enable = true;
    };
  };
}
