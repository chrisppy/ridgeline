{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) email name;
in
{
  # A wrapped git with its gitconfig in the store, colored from twinight.
  # GIT_CONFIG_GLOBAL points everything else that reads git's config (Helix's
  # gitoxide, libgit2 tools) at the same file.
  flake.modules.nixos.pc =
    { config, pkgs, ... }:
    let
      git = config.wrappers.git;
    in
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.git ];

      wrappers.git = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.git ];
        base24 = { inherit (config.base24) theme; };
        settings = {
          user = { inherit email name; };
          alias = {
            fuckit = "reset --hard";
            lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
            tasks = "grep -EI \"TODO|FIXME|HACK|OPTIMIZE|NOTE|BUG\"";
          };
          commit.verbose = "yes";
          core = {
            editor = "hx";
            excludesFile = "${pkgs.writeText "gitignore" "tags\n"}";
          };
          init.defaultBranch = "master";
          pull.rebase = true;
          push = {
            default = "simple";
            autoSetupRemote = true;
          };
        };
      };

      environment.variables.GIT_CONFIG_GLOBAL = git.constructFiles.gitconfig.outPath;
    };
}
