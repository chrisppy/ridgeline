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
      fhs = pkgs.buildFHSEnv (
        pkgs.appimageTools.defaultFhsEnvArgs
        // {
          pname = "x86sim-fhs";
          inherit version;
          targetPkgs = p: pkgs.appimageTools.defaultFhsEnvArgs.targetPkgs p ++ extraPkgs p;
          runScript = pkgs.writeShellScript "x86sim-fhs-run" ''
            export PATH="${systemd-run}/bin:$PATH"
            exec "$@"
          '';
        }
      );

      # x86sim starts its hub as a systemd user service, which runs outside the
      # FHS environment and so can't find its loader. Put such services back
      # in. Scopes (--scope) run the command themselves, already inside.
      systemd-run = pkgs.writeShellScriptBin "systemd-run" ''
        real=${pkgs.systemd}/bin/systemd-run
        all=("$@")
        opts=()
        while [ $# -gt 0 ]; do
          case "$1" in
            --scope) exec "$real" "''${all[@]}" ;;
            -p | -E | -u | --property | --setenv | --unit | --slice)
              opts+=("$1" "$2")
              shift 2
              ;;
            --)
              shift
              break
              ;;
            -*)
              opts+=("$1")
              shift
              ;;
            *) break ;;
          esac
        done
        exec "$real" "''${opts[@]}" -- "$X86SIM_NIX_FHS" "$@"
      '';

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

      # Unpacked once per version: x86sim copies files out of it and needs the
      # copies writable, which they wouldn't be from the Nix store.
      x86sim = pkgs.writeShellScriptBin "x86sim" ''
        set -eu
        dir="''${XDG_CACHE_HOME:-$HOME/.cache}/x86sim-appimage/${version}"
        if [ ! -x "$dir/AppRun" ]; then
          rm -rf "$dir"
          mkdir -p "$(dirname "$dir")"
          ${lib.getExe pkgs.appimage-run} -x "$dir" ${src} >&2
        fi
        export X86SIM_NIX_FHS=${lib.getExe fhs}
        exec "$X86SIM_NIX_FHS" "$dir/AppRun" "$@"
      '';
    in
    {
      environment.systemPackages = [ x86sim ];

      # Where x86sim mounts its macOS layer, in a user namespace (no root).
      systemd.tmpfiles.rules = [ "d /opt 0755 root root -" ];
    };
}
