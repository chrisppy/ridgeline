# NFS shares for other hosts on the tailnet. blueridge's linedrive files
# finished rips here.
_: {
  configurations.nixos.sideling.module = {
    # NFSv4 only needs 2049, and only on the tailnet (clients mount with
    # nfsvers=4.2).
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2049 ];

    services.nfs.server = {
      enable = true;
      # Tailscale's CGNAT range: only tailnet devices can mount. crossmnt
      # shows ZFS datasets nested under an export (stillhouse/data/media/
      # Movies, say); without it they appear as empty directories.
      exports = ''
        /stillhouse/data/media  100.64.0.0/10(rw,sync,no_subtree_check,crossmnt)
        /stillhouse/data/music  100.64.0.0/10(rw,sync,no_subtree_check,crossmnt)
      '';
    };
  };
}
