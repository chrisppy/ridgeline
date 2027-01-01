# ridgeline

My personal NixOS configuration, managed as a Nix flake. Every host is named
after an Appalachian ridge, and this repo is the line that runs through them.

## Hosts

| Host | Platform |
| --------- | ------------ |
| blueridge | x86_64-linux |
| sideling | x86_64-linux |
| smoky | x86_64-linux |

## Installer ISO

`just iso` (or `nix build .#iso`) builds a minimal installer at `result/iso/`.
It boots into my user with base's shell, ssh key, nix settings and caches, plus
ZFS, bcachefs, disko, nixos-facter and tack, and carries this checkout at
`/etc/ridgeline`.

To reinstall a host, boot the ISO and run:

```sh
sudo ridgeline-install --key /path/to/smoky-keys.txt smoky
```

It shows the disks in the host's disko layout and wipes them once you type the
host's name, then copies that host's own sops age key to
`/var/lib/sops-nix/key.txt`, readable only by root (under `/persist` on a host
with an ephemeral root), runs `nixos-install` and clones this repo into
`~/code/ridgeline`. Without the key the secrets don't decrypt, the login
password included. With no arguments it asks for the host and the key.

A new machine needs its host first:

1. On the ISO, `sudo nixos-facter -o facter.json` writes the hardware report.
1. Add `modules/hosts/<name>/` (`host.nix`, `imports.nix`, `disks.nix` with a
   disko layout, `facter.json`), and its age key to `.sops.yaml`; commit and
   push.
1. Install with `RIDGELINE_FLAKE=github:chrisppy/ridgeline sudo -E ridgeline-install <name>`, or rebuild the ISO so it carries the new host.

## Structure

```
modules/
  hosts/      one folder per host: host.nix, imports.nix, disks, network, facter.json
  features/   everything a host can import, one file (or folder) per feature
  meta/       the flake's own plumbing: configurations, owner, lib, devshell
secrets/      sops-nix encrypted secrets, one file per service (.sops.yaml says who can open it)
```

Every `.nix` file under `modules/` is imported (flake-parts, via devfmt's
`importTree`). A feature adds to the NixOS classes it needs
(`flake.modules.nixos.<class>`), and a host's `imports.nix` picks classes.
Programs are configured by wrapping them
([nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules))
rather than by writing files into home directories: there is no Home Manager.

## Inputs

Inputs are pinned with [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, locked in `.tack/pins.lock.json`, so there is no
`flake.lock`. The flake still works as usual (`nixos-rebuild --flake`,
`nix build`); nix only reads the lock.

- `just update` moves every pin, or `just update-input nixpkgs` just one. Every
  host has tack v2 installed, from the `tack` pin.
- `just` lists the other recipes: `switch`, `build <host>`, `upgrade` (pull
  `tested-<host>` now), `check`, `fmt`.
- The "Update tack pins" workflow does that daily and commits the lock; CI then
  promotes each host that builds to `tested-<host>` for autoUpgrade, once the
  flake check passes.
- Small third-party pins are `frozen`: the daily update skips them. "Update
  frozen pins" opens a pull request each week for versions at least 7 days old.
- `.tack/default.nix` is tack's resolver, vendored under EUPL-1.2.

## Key inputs

- [nixpkgs](https://github.com/NixOS/nixpkgs) (26.11)
- [disko](https://github.com/nix-community/disko)
- [sops-nix](https://github.com/Mic92/sops-nix)
- [nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules)
- [twinight](https://github.com/red-oxide/twinight)
- [niri](https://github.com/niri-wm/niri)
