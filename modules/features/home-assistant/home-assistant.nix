{ config, inputs, ... }:
let
  inherit (config.flake.lib) mkVHost;
in
{
  flake.modules.nixos.home-assistant =
    { config, unstable, ... }:
    let
      # HA's frontend port. Since 2026.11 its HTTP settings live in the UI
      # (Settings > System > Network), migrated from the old `http:` YAML.
      port = 8123;
    in
    {
      # Track unstable (stable lags months behind upstream, and moving Home
      # Assistant backwards can break the schemas in .storage), running
      # unstable's module with unstable's package so the two always match
      # (HA 2026.8 moved the `http:` settings into the UI, and the module
      # followed).
      disabledModules = [ "services/home-automation/home-assistant.nix" ];
      imports = [
        "${inputs.nixpkgs-unstable}/nixos/modules/services/home-automation/home-assistant.nix"
      ];

      services = {
        home-assistant = {
          enable = true;
          package = unstable.home-assistant;
          # Opens what extraComponents need: TCP 21063 and UDP 5353 (mDNS)
          # for the HomeKit Bridge.
          openFirewallForComponents = true;
          # Integrations whose Python deps get baked into the package.
          # Anything set up through the UI also needs its domain here.
          extraComponents = [
            "analytics"
            "apple_tv"
            "backup"
            "bluetooth"
            "default_config"
            "go2rtc"
            "google_translate"
            "homekit"
            "hue"
            "ipp"
            "isal"
            "marketplace"
            "met"
            "mobile_app"
            "radio_browser"
            "shopping_list"
            "sun"
            "zwave_js"
          ];

          config = {
            default_config = { };
            homeassistant.time_zone = config.time.timeZone;
          };
        };

        # Caddy proxies ha.palmerlife.online to localhost. Trusting its
        # X-Forwarded-For is now set in the UI (migrated from the old YAML).
        caddy.virtualHosts = mkVHost "ha" port;
      };

      # Unstable's module dropped openFirewall; keep the port open as before.
      networking.firewall.allowedTCPPorts = [ port ];
      # HomeKit bridges set up in the UI start at 21064 and take one port
      # each (bridges, and accessories paired on their own like locks or
      # TVs); openFirewallForComponents only opens the YAML default, 21063.
      networking.firewall.allowedTCPPortRanges = [
        {
          from = 21063;
          to = 21070;
        }
      ];

      # The bluetooth integration talks to BlueZ over D-Bus.
      hardware.bluetooth.enable = true;
    };
}
