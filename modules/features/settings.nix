_: {
  flake.modules.nixos.base = {
    nixpkgs.config.allowUnfree = true;

    nix = {
      settings = {
        auto-optimise-store = true;
        # 256 MiB instead of 64: big downloads (FreeCAD, a kernel) filled the
        # default and stalled with "download buffer is full".
        download-buffer-size = 256 * 1024 * 1024;
        experimental-features = [
          "nix-command"
          "flakes"
          "pipe-operators"
        ];
        substituters = [
          "https://red-oxide.cachix.org"
          "https://cache.manic.systems"
        ];
        trusted-substituters = [
          "https://red-oxide.cachix.org"
          "https://cache.manic.systems"
        ];
        trusted-public-keys = [
          "red-oxide.cachix.org-1:kX7CnXH4XIGlSiCojVBNK3zcka8p2po2PnfNToDYauI="
          "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
        ];
        warn-dirty = false;
      };
    };
  };
}
