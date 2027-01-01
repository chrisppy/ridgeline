_: {
  flake.modules.nixos.base = {
    boot.kernel.sysctl = {
      # Kernel addresses and the kernel log are for root only. You're in
      # systemd-journal, so `journalctl -k` still works without sudo.
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;

      # BPF programs need root, and the JIT hardens what it compiles.
      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 2;

      # Nothing here boots a new kernel with kexec.
      "kernel.kexec_load_disabled" = 1;

      # Ignore ICMP redirects, which could reroute traffic, and don't send
      # any. sideling still forwards for Tailscale; only redirects are off.
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.secure_redirects" = 0;
      "net.ipv4.conf.default.secure_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.accept_source_route" = 0;
      "net.ipv6.conf.all.accept_source_route" = 0;

      # Drop TIME-WAIT sockets on RST (RFC 1337).
      "net.ipv4.tcp_rfc1337" = 1;
    };
  };
}
