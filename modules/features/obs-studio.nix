_: {
  # OBS Studio, for recording and streaming. On niri, screen and window
  # capture go through OBS's built-in PipeWire source and niri's portal;
  # encoding uses the Arc's VA-API/QSV encoders that OBS ships with (see
  # features/intel-arc.nix), so no extra encoder plugin is needed.
  flake.modules.nixos.obs-studio =
    { pkgs, ... }:
    let
      obs-ctl = pkgs.writeShellApplication {
        name = "obs-ctl";
        runtimeInputs = [ pkgs.obs-cmd ];
        text = ''
          password_file=''${XDG_CONFIG_HOME:-$HOME/.config}/obs-cmd/password
          if [[ ! -r $password_file ]]; then
            echo "obs-ctl: put OBS's websocket password in $password_file" >&2
            exit 1
          fi
          exec obs-cmd --websocket "obsws://localhost:4455/$(<"$password_file")" "$@"
        '';
      };
    in
    {
      programs.obs-studio = {
        enable = true;
        # The "Start Virtual Camera" button, through v4l2loopback, so OBS
        # can be the camera in calls.
        enableVirtualCamera = true;
        plugins = with pkgs.obs-studio-plugins; [
          # Capture a single app's audio (a game, a browser tab's player)
          # instead of the whole output.
          obs-pipewire-audio-capture
          # Vulkan/OpenGL game capture; run the game with `obs-gamecapture`.
          obs-vkcapture
          # Background removal and blur for the webcam, no green screen.
          obs-backgroundremoval
          # Animated moves between scenes and sources.
          obs-move-transition
          # Record a single source or scene to its own file.
          obs-source-record
        ];
      };

      # Hotkeys through niri, which has no GlobalShortcuts portal for OBS's
      # own: obs-cmd talks to OBS's websocket server on port 4455. OBS
      # listens on every interface and the tailnet is a trusted firewall
      # interface, so keep the server's password on: put the same one in
      # ~/.config/obs-cmd/password, which obs-ctl reads. Turn the server on
      # once in OBS (Tools > WebSocket Server Settings).
      # (Needs the niri module, like every host that has a desktop.)
      environment.systemPackages = [ obs-ctl ];
      wrappers.niri.settings.binds = {
        "Mod+Alt+R".spawn = [
          "obs-ctl"
          "recording"
          "toggle"
        ];
        "Mod+Alt+P".spawn = [
          "obs-ctl"
          "recording"
          "toggle-pause"
        ];
        "Mod+Alt+V".spawn = [
          "obs-ctl"
          "virtual-camera"
          "toggle"
        ];
      };
    };
}
