# Working on my machines and repos

## Shell

- My shell is brush, which is Bash-compatible: give bash syntax. fish is still installed, and is the shell on sideling.
- `grep` is aliased to ripgrep (`rg`); write `rg` commands, or `command grep`
  for real grep.

## Git and GitHub

- Branch and open a PR; never push to master or main.
- Use `gh` for GitHub.

## Nix

- Repos pin their inputs with tack (`.tack/pins.toml`, locked in
  `.tack/pins.lock.json`), not flake inputs, so there is no `flake.lock`.
  Relock with `just update` / `just update-input <pin>` (or `tack update`).
- Formatting comes from red-oxide/devfmt (treefmt). Fix formatter config there,
  not with per-repo overrides. Run `just fmt` before committing.
- My NixOS config is chrisppy/ridgeline (hosts blueridge, sideling, smoky).

## red-oxide repos

- Every file carries an SPDX header, or is annotated in `REUSE.toml`;
  `reuse lint` must pass.
- CHANGELOG.md follows Keep a Changelog, with calendar versions
  (`YY.MINOR.PATCH`).
