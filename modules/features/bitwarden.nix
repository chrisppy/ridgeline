_: {
  # Bitwarden: the desktop app, and its extension in Chromium.
  flake.modules.nixos.bitwarden =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.bitwarden-desktop ];

      # Installed through Chromium's policies (ExtensionInstallForcelist), so it
      # comes back on a fresh profile. Turning on "Allow browser integration"
      # in the desktop app's settings lets the extension unlock through it.
      programs.chromium.extensions = [ "nngceckbapebfimnlniiiahkandclblb" ];
    };
}
