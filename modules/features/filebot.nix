_: {
  flake.modules.nixos.media =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        # nixpkgs only downloads it from the Wayback Machine, which turns CI
        # away (HTTP 429), so ask FileBot's own server first. The hash is
        # still nixpkgs'. Drop this once nixpkgs has another source.
        (pkgs.filebot.overrideAttrs (old: {
          src = pkgs.fetchurl {
            urls = [
              "https://get.filebot.net/filebot/FileBot_${old.version}/FileBot_${old.version}-portable.tar.xz"
            ]
            ++ old.src.urls;
            hash = old.src.outputHash;
          };
        }))
      ];
    };
}
