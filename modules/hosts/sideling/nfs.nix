# NFS shares for blueridge, whose linedrive files finished rips here.
let
  # blueridge's Tailscale address (`tailscale ip -4 blueridge`). It changes if
  # blueridge is added to the tailnet as a new machine, after a reinstall say.
  blueridge = "100.79.219.19";
in
_: {
  configurations.nixos.sideling.module = {
    # NFSv4 only needs 2049, and only on the tailnet (clients mount with
    # nfsvers=4.2).
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2049 ];

    services.nfs.server = {
      enable = true;
      # Only blueridge can mount: NFS believes the user ID a client claims, so
      # any other device let in could change or delete everything. crossmnt
      # shows ZFS datasets nested under an export (stillhouse/data/media/
      # Movies, say); without it they appear as empty directories.
      exports = ''
        /stillhouse/data/media  ${blueridge}(rw,sync,no_subtree_check,crossmnt)
        /stillhouse/data/music  ${blueridge}(rw,sync,no_subtree_check,crossmnt)
      '';
    };
  };
}
