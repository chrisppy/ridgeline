_: {
  # `z <part of a path>` jumps to the directory you've used most that
  # matches, and `zi` picks one with fzf. `cd` stays as it is. NixOS hooks
  # it into bash (and so brush) and fish.
  flake.modules.nixos.base = {
    programs.zoxide.enable = true;
  };
}
