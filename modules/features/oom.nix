_: {
  flake.modules.nixos = {
    base = {
      systemd = {
        services."nix-daemon".serviceConfig = {
          Slice = "nix-daemon.slice";
          OOMScoreAdjust = 1000;
        };
        slices."nix-daemon".sliceConfig = {
          ManagedOOMMemoryPressure = "kill";
          ManagedOOMMemoryPressureLimit = "95%";
        };
      };
    };

    # The desktops: systemd-oomd (on by default) also watches the user
    # session. When it stalls on memory, the app using the most (FreeCAD, a
    # browser) is killed rather than the whole desktop freezing.
    pc.systemd.oomd.enableUserSlices = true;
  };
}
