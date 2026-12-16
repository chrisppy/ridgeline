{ inputs, ... }:
{
  # ConstructCraft, a BIM app, and ccad, its command line and MCP server.
  flake.modules.nixos.design =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.constructcraft-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
