_: {
  # nh (github:nix-community/nh) runs the justfile's rebuilds: it shows the
  # build with nix-output-monitor, and after each one a diff of which
  # packages changed version. It also does the garbage collection.
  #
  # Garbage collection: weekly, nh drops system, root's and user
  # generations older than 30 days, but always keeps the newest 5, so
  # there's something to roll back to even after a quiet month. Then
  # everything nothing references any more. During a build, Nix also
  # collects on its own when free space drops under min-free, until there's
  # max-free.
  flake.modules.nixos.base = {
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 30d --keep 5";
      };
    };

    nix.settings = {
      min-free = 5 * 1024 * 1024 * 1024; # 5 GiB
      max-free = 20 * 1024 * 1024 * 1024; # 20 GiB
    };
  };
}
