{ inputs, ... }:
{
  # A wrapped mpv, colored from twinight. pressbox plays podcasts with it
  # (modules/features/pressbox.nix).
  flake.modules.nixos.pc =
    { config, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.mpv ];

      wrappers.mpv = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.mpv ];
        base24 = { inherit (config.base24) theme; };
      };
    };
}
