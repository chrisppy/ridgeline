_: {
  # Load each repo's dev shell on `cd` (its .envrc says `use flake`);
  # nix-direnv caches it and keeps it from being garbage-collected. NixOS's
  # module adds hooks to /etc/fish, which the wrapped fish reads, and to
  # /etc/bashrc, which bash and brush read.
  flake.modules.nixos.base = {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      silent = true;
    };
  };
}
