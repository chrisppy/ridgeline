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
          # Below the desktops' 80% for user sessions (pc, below), so under
          # memory pressure a build is killed before an app you're using.
          ManagedOOMMemoryPressureLimit = "60%";
        };
      };
    };

    # The desktops: systemd-oomd (on by default) also watches the user
    # session. When it stalls on memory, the app using the most (FreeCAD, a
    # browser) is killed rather than the whole desktop freezing.
    pc.systemd.oomd.enableUserSlices = true;
  };
}
