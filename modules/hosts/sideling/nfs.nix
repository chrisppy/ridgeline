# NFS shares for other hosts on the tailnet (tailscale0 is a trusted
# interface, so no firewall ports). blueridge's ARM writes finished rips here.
_: {
  configurations.nixos.sideling.module = {
    services.nfs.server = {
      enable = true;
      # Tailscale's CGNAT range: only tailnet devices can mount.
      exports = ''
        /stillhouse/data/media  100.64.0.0/10(rw,sync,no_subtree_check)
        /stillhouse/data/music  100.64.0.0/10(rw,sync,no_subtree_check)
      '';
    };
  };
}
