_: {
  flake.modules.nixos.autoupgrade =
    { config, lib, ... }:
    {
      system.autoUpgrade = {
        enable = true;
        # tested-<host> is only moved forward by CI after this host builds
        flake = "github:chrisppy/ridgeline/tested-${config.networking.hostName}#${config.networking.hostName}";
        operation = "switch";
        dates = lib.mkDefault "07:00";
        randomizedDelaySec = "30min";
        allowReboot = lib.mkDefault false;
        flags = [ "--refresh" ];
      };
    };
}
