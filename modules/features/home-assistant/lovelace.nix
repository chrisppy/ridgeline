# Dashboards, declared instead of edited in the UI. YAML dashboards take
# an absolute filename, so each one is rendered straight into the store.
_: {
  flake.modules.nixos.home-assistant =
    { pkgs, ... }:
    let
      yaml = pkgs.formats.yaml { };

      dashboard =
        name: args: config:
        {
          mode = "yaml";
          filename = "${yaml.generate "${name}.yaml" config}";
          require_admin = false;
          show_in_sidebar = true;
        }
        // args;

      heading = heading: {
        type = "heading";
        inherit heading;
        heading_style = "title";
      };

      # Two lights to a row on a phone.
      light = entity: {
        type = "light";
        inherit entity;
        grid_options = {
          columns = 6;
          rows = "auto";
        };
      };

      grid = cards: {
        type = "grid";
        inherit cards;
      };
    in
    {
      services.home-assistant = {
        # Overview (the module's nixos-lovelace dashboard).
        lovelaceConfig.strategy = {
          type = "original-states";
          areas = {
            hidden = [
              "bar"
              "bedroom"
              "billiards"
              "chases_room"
              "basement_entry"
              "kitchen"
              "lounge"
              "master"
              "sitting_room"
              "staircase"
              "study"
              "utility_room"
            ];
            order = [ "living_room" ];
          };
        };

        config.lovelace.dashboards = {
          # The phone layout. Keeps its old URL so the app still opens it.
          dashboard-test =
            dashboard "home"
              {
                title = "Home";
                icon = "mdi:home";
              }
              {
                views = [
                  {
                    title = "Home";
                    sections = [
                      (grid [
                        (heading "Climate Control")
                        {
                          type = "weather-forecast";
                          entity = "weather.forecast_home";
                          forecast_type = "daily";
                          show_current = true;
                          show_forecast = true;
                        }
                        {
                          type = "thermostat";
                          entity = "climate.t6_pro_z_wave_programmable_thermostat_with_smartstart";
                        }
                      ])
                      (grid (
                        [ (heading "Lights") ]
                        ++ map light [
                          "light.master_bed_roxy"
                          "light.master_bed_chris"
                          "light.chases_room"
                          "light.staircase"
                          "light.sitting_room"
                          "light.living_room"
                          "light.study"
                          "light.basement"
                        ]
                      ))
                      (grid [
                        (heading "Status")
                        {
                          type = "entities";
                          entities = [ "person.chris_palmer" ];
                        }
                        {
                          type = "entities";
                          entities = [ "person.roxy_palmer" ];
                        }
                      ])
                    ];
                  }
                ];
              };

          # YAML dashboard URLs need a hyphen; only the built-in "map" is exempt.
          map-view = dashboard "map" {
            title = "Map";
            icon = "mdi:map";
          } { strategy.type = "map"; };
        };
      };
    };
}
