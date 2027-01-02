{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) email name;
in
{
  # A wrapped git with its gitconfig in the store, colored from twinight.
  # GIT_CONFIG_GLOBAL points everything else that reads git's config (Helix's
  # gitoxide, libgit2 tools) at the same file.
  flake.modules.nixos.pc =
    {
      config,
      lib,
      pkgs,
      ...
    }:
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
            pager = lib.getExe pkgs.delta;
          };
          # delta pages diffs (git diff, log -p, show, add -p): side by side,
          # with line numbers and word-level changes, highlighted with
          # twinight's bat theme from bat's cache (BAT_CACHE_PATH,
          # modules/features/bat.nix). n and N jump between files.
          delta = {
            navigate = true;
            line-numbers = true;
            side-by-side = true;
            syntax-theme = "base24";
          };
          interactive.diffFilter = "${lib.getExe pkgs.delta} --color-only";
          merge.conflictStyle = "zdiff3";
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
