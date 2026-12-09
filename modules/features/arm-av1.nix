# GPU AV1 for ARM's rips. The HandBrake in ARM's image can't drive a
# Battlemage card (its QSV runtime is too old) and nixpkgs' HandBrake has no
# QSV encoders, but nixpkgs' ffmpeg-full has av1_qsv. So ARM only rips
# (SKIP_TRANSCODE: true in its arm.yaml) and this timer encodes each
# finished rip to 10-bit AV1 on the GPU, then moves it into the library.
_: {
  flake.modules.nixos.arm-av1 =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config) arm;
      cfg = config.arm.av1;

      encode = pkgs.writeShellApplication {
        name = "arm-av1";
        runtimeInputs = with pkgs; [
          coreutils
          findutils
          ffmpeg-full
          rsync
        ];
        text = ''
          src=${lib.escapeShellArg "${arm.mediaDir}/completed"}
          work="$src/.av1"
          declare -A dest=(
            [movies]=${lib.escapeShellArg cfg.moviesDir}
            [tv]=${lib.escapeShellArg cfg.tvDir}
          )

          for kind in movies tv; do
            for dir in "$src/$kind"/*/; do
              [[ -d $dir ]] || continue
              # ARM moves files in one at a time; leave a folder alone until
              # nothing in it has changed for 10 minutes.
              if [[ -n $(find "$dir" -mmin -10 -print -quit) ]]; then
                continue
              fi

              name=$(basename "$dir")
              out="$work/$kind/$name"
              echo "encoding $kind/$name"

              while IFS= read -r -d "" f; do
                rel=''${f#"$dir"}
                target="$out/''${rel%.*}.mkv"
                [[ -e $target ]] && continue # done in an earlier run
                mkdir -p "$(dirname "$target")"
                # Video to 10-bit AV1 on the GPU (deinterlacing interlaced
                # DVD frames first); audio, subtitles and chapters copied.
                ffmpeg -nostdin -hide_banner -loglevel warning -stats -y \
                  -init_hw_device qsv=hw:${lib.escapeShellArg cfg.device} \
                  -filter_hw_device hw \
                  -i "$f" \
                  -map 0 -c copy \
                  -vf "bwdif=deint=interlaced,format=p010le,hwupload=extra_hw_frames=64" \
                  -c:v av1_qsv -preset ${lib.escapeShellArg cfg.preset} \
                  -global_quality ${toString cfg.quality} \
                  "$target.part.mkv"
                mv "$target.part.mkv" "$target"
              done < <(find "$dir" -type f -name '*.mkv' -print0)

              # rsync writes to a temp name and renames, so Jellyfin never
              # sees a half-copied file.
              rsync -a --remove-source-files "$out/" "''${dest[$kind]}/$name/"
              rm -rf "$out" "$dir"
              echo "done $kind/$name"
            done
          done
        '';
      };
    in
    {
      options.arm.av1 = {
        device = lib.mkOption {
          type = lib.types.str;
          description = "Render node of the GPU to encode on.";
        };
        quality = lib.mkOption {
          type = lib.types.ints.between 1 51;
          default = 28;
          description = "av1_qsv ICQ quality; lower is better and bigger.";
        };
        preset = lib.mkOption {
          type = lib.types.str;
          default = "slower";
          description = "av1_qsv preset (veryfast ... veryslow).";
        };
        moviesDir = lib.mkOption {
          type = lib.types.str;
          description = "Library folder for encoded movies.";
        };
        tvDir = lib.mkOption {
          type = lib.types.str;
          description = "Library folder for encoded shows.";
        };
        interval = lib.mkOption {
          type = lib.types.str;
          default = "*:0/15";
          description = "How often to look for finished rips (systemd calendar).";
        };
      };

      config = {
        environment.systemPackages = [ encode ];

        systemd = {
          services.arm-av1 = {
            description = "Encode ARM's finished rips to AV1 and move them to the library";
            unitConfig.RequiresMountsFor = [
              cfg.moviesDir
              cfg.tvDir
            ];
            serviceConfig = {
              Type = "oneshot";
              ExecStart = lib.getExe encode;
              User = arm.user;
              Group = config.users.users.${arm.user}.group;
              SupplementaryGroups = [ "render" ];
              Nice = 10;
              IOSchedulingClass = "idle";
            };
          };
          timers.arm-av1 = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = cfg.interval;
              Persistent = true;
            };
          };
        };
      };
    };
}
