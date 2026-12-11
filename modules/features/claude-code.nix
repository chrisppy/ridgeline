{ inputs, ... }:
{
  # Claude Code on desktops, wrapped: the LSP servers come in as a plugin
  # (--plugin-dir) and the allow list as extra settings (--settings), so
  # ~/.claude/settings.json stays yours to change. CLAUDE.md is the
  # system-wide one in /etc/claude-code, which Claude Code reads for every
  # user.
  flake.modules.nixos.pc =
    { lib, pkgs, ... }:
    let
      # Claude Code ships every few days, and stable's lags; unstable keeps up.
      # Imported (not legacyPackages) because claude-code is unfree.
      unstable = import inputs.nixpkgs-unstable {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
      json = pkgs.formats.json { };

      # Same servers as the editor (modules/features/helix/languages).
      plugin = pkgs.linkFarm "claude-code-ridgeline" {
        ".claude-plugin/plugin.json" = json.generate "plugin.json" { name = "ridgeline"; };
        ".lsp.json" = json.generate "lsp.json" {
          nix = {
            command = lib.getExe pkgs.nixd;
            extensionToLanguage.".nix" = "nix";
          };
          rust = {
            command = lib.getExe pkgs.rust-analyzer;
            extensionToLanguage.".rs" = "rust";
          };
        };
      };

      # Read-only commands that don't need asking; lists merge with the ones
      # in your own settings.
      settings = json.generate "claude-code-settings.json" {
        permissions.allow = [
          "Bash(git status:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git show:*)"
          "Bash(rg:*)"
          "Bash(nix eval:*)"
          "Bash(nix flake show:*)"
          "Bash(nix flake metadata:*)"
          "Bash(just --list)"
          "Bash(gh pr view:*)"
          "Bash(gh pr checks:*)"
        ];
      };

      claude-code = pkgs.symlinkJoin {
        name = "claude-code-wrapped";
        paths = [ unstable.claude-code ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/claude \
            --add-flags ${lib.escapeShellArg "--plugin-dir ${plugin} --settings ${settings}"}
        '';
        inherit (unstable.claude-code) meta;
      };
    in
    {
      environment = {
        systemPackages = [ claude-code ];
        etc."claude-code/CLAUDE.md".source = ./claude-code.md;
      };
    };
}
