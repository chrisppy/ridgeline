{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  # `ridgeline-install HOST`: installs a host from the ISO in one go. It
  # partitions and mounts the host's disko layout, runs nixos-install, puts
  # the host's sops age key in place (secrets fail to decrypt without it)
  # and clones ridgeline into ~/code/ridgeline. Only for hosts with a disko
  # layout; a new machine needs its modules/hosts/<name>/ committed first
  # (see the README).
  configurations.nixos.iso.module =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "ridgeline-install";
          runtimeInputs = [
            inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
            pkgs.coreutils
            pkgs.git
            pkgs.jq
            pkgs.nixos-install-tools
            pkgs.util-linux
          ];
          text = ''
            usage() {
              cat <<USAGE
            Usage: ridgeline-install [--key FILE] [--yes] [HOST]

            Wipes HOST's disks (from its disko layout), installs HOST from
            ridgeline, copies the sops age key in and clones the repo.

              --key FILE  HOST's own age key (from age-keygen; each host has a
                          different one); asked for when not given
              --yes       don't ask before wiping the disks
              HOST        asked for when not given

            The flake is /etc/ridgeline (this ISO's checkout), or
            \$RIDGELINE_FLAKE.
            USAGE
            }

            flake=''${RIDGELINE_FLAKE:-/etc/ridgeline}
            user=${username}
            repo=https://github.com/chrisppy/ridgeline
            key=""
            yes=0
            host=""

            while (($#)); do
              case $1 in
                --key) key=$2; shift 2 ;;
                --yes) yes=1; shift ;;
                -h | --help) usage; exit 0 ;;
                -*) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
                *) host=$1; shift ;;
              esac
            done

            if ((EUID != 0)); then
              echo "Run it as root: sudo ridgeline-install ..." >&2
              exit 1
            fi

            # Hosts that have a disko layout (the ISO itself doesn't).
            mapfile -t hosts < <(
              nix eval --json "$flake#nixosConfigurations" --apply '
                cs: builtins.filter
                  (n: ((builtins.getAttr n cs).config.disko.devices.disk or { }) != { })
                  (builtins.attrNames cs)
              ' | jq -r '.[]'
            )

            if [[ -z $host ]]; then
              echo "Which host?"
              select host in "''${hosts[@]}"; do
                [[ -n $host ]] && break
              done
            fi

            if ! printf '%s\n' "''${hosts[@]}" | grep -qx -- "$host"; then
              echo "$host isn't a ridgeline host with a disko layout: ''${hosts[*]}" >&2
              exit 1
            fi

            echo
            echo "These disks will be wiped for $host:"
            nix eval --json "$flake#nixosConfigurations.$host.config.disko.devices.disk" \
              --apply 'builtins.mapAttrs (_: d: d.device)' \
              | jq -r 'to_entries[] | "\(.key) \(.value)"' \
              | while read -r name device; do
                  if [[ -e $device ]]; then
                    echo "  $name: $device"
                    lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "$device" | sed 's/^/    /'
                  else
                    echo "  $name: $device (not found)" >&2
                    exit 1
                  fi
                done

            if ((!yes)); then
              echo
              read -rp "Type $host to wipe them and install: " answer
              if [[ $answer != "$host" ]]; then
                echo "Stopped; nothing was changed."
                exit 1
              fi
            fi

            if [[ -z $key ]]; then
              echo
              echo "$host's sops age key lets the new system decrypt its secrets."
              read -rp "Path to it, or Enter to skip: " key
            fi
            if [[ -n $key && ! -f $key ]]; then
              echo "$key doesn't exist." >&2
              exit 1
            fi

            # Where this host looks for it (modules/features/sops.nix).
            key_file=$(nix eval --raw "$flake#nixosConfigurations.$host.config.sops.age.keyFile")

            echo
            echo "==> Partitioning and mounting"
            disko --mode destroy,format,mount --yes-wipe-all-disks --flake "$flake#$host"

            # Before nixos-install, so its activation can decrypt the
            # secrets. Root-only.
            if [[ -n $key ]]; then
              install -d -m 700 "/mnt$(dirname "$key_file")"
              install -m 400 "$key" "/mnt$key_file"
            fi

            echo "==> Installing $host"
            nixos-install --flake "$flake#$host" --no-root-passwd --no-channel-copy

            echo "==> Cloning ridgeline"
            if ! git clone --quiet "$repo" "/mnt/home/$user/code/ridgeline"; then
              echo "Couldn't clone $repo (offline?); clone it after booting." >&2
            fi

            nixos-enter --root /mnt -c "chown -R $user: /home/$user"

            echo
            echo "$host is installed. Remove the ISO and reboot."
            if [[ -z $key ]]; then
              echo "Without the age key its secrets won't decrypt, the login password"
              echo "included. Before rebooting, put it at /mnt$key_file,"
              echo "owned by root with mode 400."
            fi
          '';
        })
      ];
    };
}
