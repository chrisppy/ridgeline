# Every input is a tack pin (.tack/pins.toml); every host has tack installed

host := `hostname`

# List available recipes
default:
    @just --list

# Build and switch this host to the local checkout
switch:
    sudo nixos-rebuild switch --flake .#{{ host }}

# Build and activate on next boot
boot:
    sudo nixos-rebuild boot --flake .#{{ host }}

# Activate without adding a boot entry
test:
    sudo nixos-rebuild test --flake .#{{ host }}

# Build a host without switching, e.g. `just build sideling`
build target=host:
    nixos-rebuild build --flake .#{{ target }}

# Build the installer ISO into result/iso/
iso:
    nix build .#iso

# Pull this host's tested-<host> branch now, like the nightly autoUpgrade
upgrade:
    sudo systemctl start nixos-upgrade.service
    journalctl -fu nixos-upgrade.service

# Update every tack pin
update:
    tack update

# Update specific pins, e.g. `just update-input nixpkgs birdland`
update-input +inputs:
    tack update {{ inputs }}

# Check flake outputs and evaluation
check:
    nix flake check

# Format Nix and other configured files
fmt:
    nix fmt

# Draw the hosts and network (result/main.svg, result/network.svg)
topology:
    nix build .#topology.x86_64-linux.config.output

# Remove local build results
clean:
    rm -f result result-*
