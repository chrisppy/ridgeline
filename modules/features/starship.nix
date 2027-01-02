{ inputs, ... }:
{
  # A wrapped starship with its starship.toml in the store, colored from
  # twinight. fish and brush start it (modules/features/fish.nix, brush.nix).
  flake.modules.nixos.base =
    { config, lib, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.starship ];

      wrappers.starship = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.starship ];
        base24 = { inherit (config.base24) theme; };
        settings = {
          add_newline = true;
          command_timeout = 200;
          format = lib.concatStrings [
            "["
            "$directory"
            "$git_branch"
            "$git_status"
            "]"
            "("
            "$style"
            ")"
            "$character"
          ];

          character = {
            error_symbol = "[✗](bold cyan)";
            success_symbol = "[❯](bold cyan)";
          };
          directory = {
            truncation_length = 2;
            truncation_symbol = "…/";
            repo_root_style = "bold cyan";
            repo_root_format = "[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
          };
          git_branch.style = "italic cyan";
          git_status = {
            style = "cyan";
            conflicted = "";
            up_to_date = "";
          };
        };
      };
    };
}
