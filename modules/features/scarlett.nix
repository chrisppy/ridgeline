_: {
  # Focusrite Scarlett Solo (3rd Gen). It's class compliant, so audio works as
  # is; this adds its controls, a mono mic for OBS and calls, and no
  # suspending.
  #
  # alsa-scarlett-gui sets 48V phantom power, Air, Inst/Line and direct
  # monitoring through the kernel's scarlett2 driver. The Solo ships in "MSD
  # mode" (it shows up as a USB stick with Focusrite's installer), which hides
  # those controls: turn MSD mode off in alsa-scarlett-gui once, then unplug
  # and replug the Solo. It remembers.
  flake.modules.nixos.scarlett =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.alsa-scarlett-gui ];

      # The Solo's input node gets a fixed name (its real one ends in the
      # serial number) so the mic below can find it, and neither direction
      # suspends when idle, which makes it pop and clip the first moment of
      # sound.
      services.pipewire.wireplumber.extraConfig."50-scarlett-solo" = {
        "monitor.alsa.rules" = [
          {
            matches = [ { "node.name" = "~alsa_input\\.usb-Focusrite_Scarlett_Solo_USB.*"; } ];
            actions.update-props = {
              "node.name" = "scarlett-solo-input";
              "session.suspend-timeout-seconds" = 0;
            };
          }
          {
            matches = [ { "node.name" = "~alsa_output\\.usb-Focusrite_Scarlett_Solo_USB.*"; } ];
            actions.update-props."session.suspend-timeout-seconds" = 0;
          }
        ];
      };

      # The Solo records one stereo pair: the XLR mic on the left, the
      # instrument jack on the right, so apps hear the mic in one ear only.
      # "Scarlett Solo Mic" is the left channel alone, as a mono source; pick
      # it in OBS and in calls.
      services.pipewire.extraConfig.pipewire."90-scarlett-solo-mic" = {
        "context.modules" = [
          {
            name = "libpipewire-module-loopback";
            args = {
              "node.description" = "Scarlett Solo Mic";
              "capture.props" = {
                "node.name" = "capture.scarlett-solo-mic";
                "target.object" = "scarlett-solo-input";
                "audio.position" = [ "FL" ];
                "stream.dont-remix" = true;
                "node.passive" = true;
              };
              "playback.props" = {
                "node.name" = "scarlett-solo-mic";
                "media.class" = "Audio/Source";
                "audio.position" = [ "MONO" ];
              };
            };
          }
        ];
      };
    };
}
