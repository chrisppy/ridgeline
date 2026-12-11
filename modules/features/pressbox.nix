{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) username;
  inherit (config.flake.lib) mkDomain mkVHost;
  name = "feeds";
  port = 7070;
in
{
  flake.modules = {
    nixos.pressbox = {
      imports = [ inputs.pressbox.nixosModules.default ];
      services = {
        pressbox = {
          enable = true;
          address = "127.0.0.1";
          inherit port;
          users = {
            ${username} = {
              admin = true;
              feeds = {
                # Tags are topics (baseball, nix, rust, linux, homelab, cad,
                # dev) plus `podcast`, to filter audio apart from reading.
                # fullText fetches each item's page, for feeds that only carry
                # a summary: podcasts carry their show notes, and Chris and
                # red-oxide publish whole posts, so they go without.
                "Baltimore-Orioles" = {
                  url = "https://www.mlb.com/orioles/feeds/news/rss.xml";
                  fullText = true;
                  tags = [ "baseball" ];
                };
                "Chris" = {
                  url = "https://chris.palmerlife.online/atom.xml";
                  tags = [
                    "dev"
                    "nix"
                    "rust"
                  ];
                };
                "Frederick-Keys" = {
                  url = "https://www.milb.com/frederick/feeds/news/rss.xml";
                  fullText = true;
                  tags = [ "baseball" ];
                };
                "FreeCAD" = {
                  url = "https://blog.freecad.org/feed/";
                  fullText = true;
                  tags = [ "cad" ];
                };
                "HomeAssistant" = {
                  url = "https://www.home-assistant.io/atom.xml";
                  fullText = true;
                  tags = [ "homelab" ];
                };
                "Jellyfin" = {
                  url = "https://jellyfin.org/posts/atom.xml";
                  fullText = true;
                  tags = [ "homelab" ];
                };
                "NixOS" = {
                  url = "https://nixos.org/blog/announcements-rss.xml";
                  fullText = true;
                  tags = [ "nix" ];
                };
                "nrdxp" = {
                  url = "https://nrd.sh/feed.xml";
                  fullText = true;
                  tags = [ "nix" ];
                };
                "red-oxide" = {
                  url = "https://red-oxide.org/atom.xml";
                  tags = [
                    "dev"
                    "nix"
                    "rust"
                  ];
                };
                "Rustlang" = {
                  url = "https://blog.rust-lang.org/feed.xml";
                  fullText = true;
                  tags = [ "rust" ];
                };
                "Tailscale" = {
                  url = "https://tailscale.com/blog/index.xml";
                  fullText = true;
                  tags = [ "homelab" ];
                };
                "This-Week-in-Ekala" = {
                  url = "https://ekala-project.github.io/twie/atom.xml";
                  fullText = true;
                  tags = [ "nix" ];
                };
                "Tokio" = {
                  url = "https://tokio.rs/blog/index.xml";
                  fullText = true;
                  tags = [ "rust" ];
                };
                "Yorik" = {
                  url = "https://www.uncreated.net/yorik/?feed";
                  fullText = true;
                  tags = [ "cad" ];
                };
                "Linux-Unplugged" = {
                  url = "https://feeds.jupiterbroadcasting.com/lup";
                  tags = [
                    "linux"
                    "podcast"
                  ];
                };
                "The-Launch" = {
                  url = "https://serve.podhome.fm/rss/04b078f9-b3e8-4363-a576-98e668231306";
                  tags = [
                    "linux"
                    "podcast"
                  ];
                };
                "This-Week-in-Bitcoin" = {
                  url = "https://feeds.fountain.fm/40huHEEF6JMPGYctMuUI";
                  tags = [ "podcast" ];
                };
                "Jupiter-Extras" = {
                  url = "https://feeds.fireside.fm/extras/rss";
                  tags = [
                    "linux"
                    "podcast"
                  ];
                };
                "Coder-Radio" = {
                  url = "https://coder.show/rss";
                  tags = [
                    "dev"
                    "podcast"
                  ];
                };
              };
            };
          };
        };
        caddy.virtualHosts = mkVHost name port;
      };
    };
    # The clients, as pressbox's wrappers with the server baked in. Podcasts
    # play in `mpv` from the PATH: the wrapped one (modules/features/mpv.nix).
    nixos.pc =
      { pkgs, ... }:
      let
        server = "https://${mkDomain name}";
      in
      {
        environment.systemPackages = map (client: client.wrap { inherit pkgs server; }) (
          with inputs.pressbox.wrappers;
          [
            pressbox
            pressbox-iced
          ]
        );
      };
  };
}
