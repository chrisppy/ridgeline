# HausPanel (github:alpacalabs-de/hauspanel): a custom integration that adds
# HausPanel, MobilePanel and SecurityPanel to the sidebar. It is pinned with
# tack and installed as a custom component rather than through HACS, so its
# version lives in .tack like everything else. It has no Python requirements,
# and the components it needs (http, frontend, panel_custom, websocket_api)
# come with default_config. After a deploy, add it once in the UI: Settings >
# Devices & services > Add integration > HausPanel.
{ inputs, ... }:
{
  flake.modules.nixos.home-assistant =
    { lib, unstable, ... }:
    {
      services.home-assistant.customComponents = [
        # Built against unstable, like the Home Assistant package itself.
        (unstable.buildHomeAssistantComponent {
          owner = "alpacalabs-de";
          domain = "hauspanel";
          inherit (lib.importJSON "${inputs.hauspanel}/custom_components/hauspanel/manifest.json") version;
          src = inputs.hauspanel;
        })
      ];
    };
}
