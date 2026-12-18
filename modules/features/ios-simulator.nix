_: {
  # x86Sim (github.com/x86sim/x86sim): Apple's iOS, watchOS and tvOS
  # simulators on Linux, and the toolchain to build apps for them. Its
  # simulators, SDK and devices live in ~/.local/share and ~/.cache, not here.
  flake.modules.nixos.ios-simulator =
    { lib, pkgs, ... }:
    let
      version = "0.9.0";

      src = pkgs.fetchurl {
        url = "https://github.com/x86sim/x86sim/releases/download/v${version}/x86sim-${version}-x86_64.AppImage";
        hash = "sha256-R80qgSMloB7xL5oKL00c1ke+YKCDseXhnx2MCPWxq6A=";
      };

      # `x86sim dev` builds Swift tools, so compilers and headers have to be
      # inside the FHS environment (x86sim's docs/USAGE.md, "NixOS").
      appimage-run = pkgs.appimage-run.override {
        extraPkgs =
          p: with p; [
            (python3.withPackages (ps: [
              ps.pip
              ps.virtualenv
            ]))
            bzip2.dev
            curl
            curl.dev
            ffmpeg
            gcc
            gcc.cc
            git
            glibc.dev
            iproute2
            libedit
            libimobiledevice
            libimobiledevice-glue
            libimobiledevice-glue.dev
            libimobiledevice.dev
            libplist
            libplist.dev
            librsvg
            libusb1.dev
            libusbmuxd
            libuuid
            libxml2
            libxml2.dev
            linuxHeaders
            ncurses
            openssl
            openssl.dev
            pkg-config
            sqlite
            sqlite.dev
            stdenv.cc.cc.lib
            unzip
            usbmuxd
            xz.dev
            zip
            zlib
            zlib.dev
          ];
      };

      # Unpacked once per version, then run with -w: plain `appimage-run FILE`
      # prints a line to stdout first, which doesn't belong in MCP's stdio.
      x86sim = pkgs.writeShellScriptBin "x86sim" ''
        set -eu
        dir="''${XDG_CACHE_HOME:-$HOME/.cache}/x86sim-appimage/${version}"
        if [ ! -x "$dir/AppRun" ]; then
          rm -rf "$dir"
          mkdir -p "$(dirname "$dir")"
          ${lib.getExe appimage-run} -x "$dir" ${src} >&2
        fi
        exec ${lib.getExe appimage-run} -w "$dir" -- "$@"
      '';
    in
    {
      environment.systemPackages = [ x86sim ];

      # Where x86sim mounts its macOS layer, in a user namespace (no root).
      systemd.tmpfiles.rules = [ "d /opt 0755 root root -" ];
    };
}
