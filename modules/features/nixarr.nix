# Sonarr, Radarr and Prowlarr, with Transmission confined to a ProtonVPN
# WireGuard tunnel, via nixarr (github.com/rasmus-kirk/nixarr). Home LAN only,
# not the tailnet: http://sideling:8989 Sonarr, :7878 Radarr, :9696 Prowlarr
# and :9091 Transmission, open on the LAN interface alone.
#
# The library stays /stillhouse/data/media/{Movies,TV Shows}, Jellyfin's and
# linedrive's: set those as the root folders in Sonarr and Radarr. nixarr's
# own media directory only holds downloads.
{ config, inputs, ... }:
let
  owner = config.flake.meta.owner.username;
  library = "/stillhouse/data/media";
  # ProtonVPN's WireGuard gateway, which answers NAT-PMP.
  protonGateway = "10.2.0.1";
  # The VPN namespace's own address, as VPN-Confinement sets it up.
  namespace = "192.168.15.1";
  lan = "enp3s0";
in
{
  flake.modules.nixos.nixarr =
    { config, pkgs, ... }:
    let
      cfg = config.nixarr;
      auth = {
        required = "DisabledForLocalAddresses";
        method = "Forms";
      };
    in
    {
      imports = [ inputs.nixarr.nixosModules.default ];

      # The wg-quick config from ProtonVPN (WireGuard, a P2P server, with
      # "NAT-PMP (Port Forwarding)" on), whole, as one sops value.
      sops.secrets.protonvpn_wg_conf = { };

      nixarr = {
        enable = true;
        mediaDir = "/stillhouse/data/nixarr";
        stateDir = "/var/lib/nixarr";
        # The owner in the media group, so the library stays theirs to edit.
        mediaUsers = [ owner ];

        vpn = {
          enable = true;
          wgConf = config.sops.secrets.protonvpn_wg_conf.path;
          # Only this host reaches into the namespace (nixarr's nginx, over
          # its bridge), not the LAN directly: port mappings into it would
          # skip the firewall.
          exposeOnLAN = false;
          accessibleFrom = [ "192.168.15.0/24" ];
        };

        transmission = {
          enable = true;
          vpn.enable = true;
          # Placeholder: protonvpn-port-forward sets the real one.
          peerPort = 51413;
          # Transmission answers only Host names it knows (and IP addresses).
          # nixarr's nginx on :9091 forwards the LAN into the namespace.
          extraSettings.rpc-host-whitelist = "sideling,sideling.*";
        };

        sonarr = {
          enable = true;
          settings-sync.transmission.enable = true;
        };
        radarr = {
          enable = true;
          settings-sync.transmission.enable = true;
        };
        prowlarr = {
          enable = true;
          # Sonarr and Radarr as Prowlarr apps, so indexers reach both.
          settings-sync.enable-nixarr-apps = true;
        };
      };

      # nixarr's settings sync talks to each app's API from this host, and
      # needs them to skip sign-in for local addresses, which the whole LAN
      # counts as. Forms sign-in still applies to anything else.
      services = {
        sonarr.settings.auth = auth;
        radarr.settings.auth = auth;
        prowlarr.settings.auth = auth;
      };

      # The LAN only: not tailscale0, and not the VPN.
      networking.firewall.interfaces.${lan}.allowedTCPPorts = [
        cfg.sonarr.port
        cfg.radarr.port
        cfg.prowlarr.port
        cfg.transmission.uiPort
      ];

      # ProtonVPN forwards a port per session, and only while it's asked again
      # every minute over NAT-PMP. Keep it mapped, and Transmission's peer port
      # in step, from inside the VPN namespace. The namespace's firewall drops
      # incoming connections except on ports fixed at build time, so open this
      # one there too, in a chain of its own.
      systemd.services.protonvpn-port-forward = {
        description = "Keep ProtonVPN's forwarded port and Transmission's peer port in step";
        after = [ "transmission.service" ];
        bindsTo = [ "transmission.service" ];
        wantedBy = [ "transmission.service" ];
        vpnConfinement = {
          enable = true;
          vpnNamespace = "wg";
        };
        path = [
          pkgs.iptables
          pkgs.libnatpmp
          pkgs.transmission_4
          pkgs.gnugrep
          pkgs.coreutils
        ];
        script = ''
          iptables -w -N proton-peer 2>/dev/null || iptables -w -F proton-peer
          iptables -w -C INPUT -i wg0 -j proton-peer 2>/dev/null \
            || iptables -w -A INPUT -i wg0 -j proton-peer

          last=""
          while true; do
            natpmpc -a 1 0 udp 60 -g ${protonGateway} >/dev/null
            port=$(natpmpc -a 1 0 tcp 60 -g ${protonGateway} \
              | grep -oP 'Mapped public port \K[0-9]+' | tail -1)
            if [ -z "$port" ]; then
              echo "NAT-PMP gave no port; is port forwarding on in the WireGuard config?" >&2
              exit 1
            fi
            if [ "$port" != "$last" ]; then
              iptables -w -F proton-peer
              iptables -w -A proton-peer -p tcp --dport "$port" -j ACCEPT
              iptables -w -A proton-peer -p udp --dport "$port" -j ACCEPT
              transmission-remote ${namespace}:${toString cfg.transmission.uiPort} --port "$port"
              echo "forwarded port: $port"
              last=$port
            fi
            sleep 45
          done
        '';
        serviceConfig = {
          Restart = "always";
          RestartSec = 15;
        };
      };

      # Sonarr and Radarr (the media group) rename and file into the library,
      # next to the owner and linedrive. These keep the top folders right;
      # what's already in them needs a one-time chgrp and chmod.
      systemd.tmpfiles.rules = [
        "z '${library}/Movies'   2775 ${owner} media - -"
        "z '${library}/TV Shows' 2775 ${owner} media - -"
      ];
    };
}
