_: {
  flake.modules.nixos.libation =
    { unstable, ... }:
    {
      environment.systemPackages = with unstable; [
        libation
      ];
    };
}
