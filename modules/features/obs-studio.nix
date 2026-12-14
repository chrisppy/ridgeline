_: {
  # OBS Studio, for recording and streaming. On niri, screen and window
  # capture go through OBS's built-in PipeWire source and niri's portal;
  # encoding uses the Arc's VA-API/QSV encoders that OBS ships with (see
  # features/intel-arc.nix), so no extra encoder plugin is needed.
  flake.modules.nixos.obs-studio =
    { pkgs, ... }:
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
      # own: obs-cmd talks to OBS's websocket server on localhost:4455. Turn
      # it on once in OBS (Tools > WebSocket Server Settings) with
      # authentication off; the firewall keeps 4455 off the network.
      # (Needs the niri module, like every host that has a desktop.)
      environment.systemPackages = [ pkgs.obs-cmd ];
      wrappers.niri.settings.binds = {
        "Mod+Alt+R".spawn = [
          "obs-cmd"
          "recording"
          "toggle"
        ];
        "Mod+Alt+P".spawn = [
          "obs-cmd"
          "recording"
          "toggle-pause"
        ];
        "Mod+Alt+V".spawn = [
          "obs-cmd"
          "virtual-camera"
          "toggle"
        ];
      };
    };
}
