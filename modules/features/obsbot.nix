_: {
  # obsbotctl, the CLI from OBSCura (github.com/kenvandine/obscura), for the
  # OBSBOT Meet 2's settings that OBSBOT Center handles on Windows and macOS.
  # It talks to the camera's UVC extension unit through /dev/videoN, which
  # the owner can already open through the video group (meta/owner.nix), and
  # it uses no vendor SDK. Its Meet 2 profile is unverified upstream.
  #
  # Plain webcam, no AI framing or gestures:
  #   obsbotctl set ai_mode off
  #   obsbotctl set gesture_control off
  #
  # The plain UVC controls (focus, exposure, white balance, zoom) are in
  # cameractrls, a GUI that also previews, and v4l2-ctl (v4l-utils); list the
  # formats with `v4l2-ctl --list-formats-ext` to pick MJPEG 4K or 1080p60 in
  # OBS.
  flake.modules.nixos.obsbot =
    { pkgs, ... }:
    let
      src = pkgs.fetchFromGitHub {
        owner = "kenvandine";
        repo = "obscura";
        rev = "8a3e3969ad38bfe9ae801ef80290c771151d6f6d";
        hash = "sha256-jN1+P187WywIkcPKwCSUUa/rxrrrT9nX9qfoNwz15Ak=";
      };

      obsbotctl = pkgs.rustPlatform.buildRustPackage {
        pname = "obsbotctl";
        version = "0.1.0-unstable-2026-11-16";
        inherit src;
        # Vendors the whole workspace lock (the Tauri app's crates too); only
        # the CLI and its library are built.
        cargoHash = "sha256-GDKHwxTBfgtO19nEuDT35RtyvvTaIbfQF1Kbw371S8A=";
        cargoBuildFlags = [
          "-p"
          "obsbotctl"
        ];
        cargoTestFlags = [
          "-p"
          "obsbotctl"
          "-p"
          "obsbot-core"
        ];
        # v4l2-sys-mit generates its V4L2 bindings with bindgen.
        nativeBuildInputs = [ pkgs.rustPlatform.bindgenHook ];
        meta = {
          description = "Command-line control for OBSBOT webcams";
          homepage = "https://github.com/kenvandine/obscura";
          license = pkgs.lib.licenses.gpl3Plus;
          mainProgram = "obsbotctl";
          platforms = pkgs.lib.platforms.linux;
        };
      };
    in
    {
      environment.systemPackages = [
        obsbotctl
        pkgs.cameractrls-gtk4
        pkgs.v4l-utils
      ];
    };
}
