{
  config,
  lib,
  pkgs,
  host,
  ...
}:
let
  home = config.home.homeDirectory;
  localMusic = "${home}/music";
  localBeets = "${config.xdg.dataHome}/beets-state";
  stagingDir = "${config.xdg.stateHome}/music-sync";
  remote = "homelab";
  remoteRoot = "/mnt/pve-backup";
  remoteMusic = "${remote}:${remoteRoot}/music/";
  remoteBeets = "${remote}:${remoteRoot}/beets-state/";

  musicSync = pkgs.writeShellApplication {
    name = "music-sync";
    runtimeInputs = with pkgs; [
      coreutils
      openssh
      rsync
      sqlite
    ];
    text = ''
      set -euo pipefail

      host_mode=${lib.escapeShellArg host}
      local_music=${lib.escapeShellArg localMusic}
      local_beets=${lib.escapeShellArg localBeets}
      staging=${lib.escapeShellArg stagingDir}
      remote=${lib.escapeShellArg remote}
      remote_music=${lib.escapeShellArg remoteMusic}
      remote_beets=${lib.escapeShellArg remoteBeets}
      ssh_opts=(-o BatchMode=yes -o ConnectTimeout=5 -o ConnectionAttempts=1)
      rsync_opts=(-aH --partial --timeout=60 --info=stats2)

      if [[ ! -d $local_music ]]; then
        echo "music-sync: missing $local_music (skip)" >&2
        exit 0
      fi

      if ! ssh "''${ssh_opts[@]}" "$remote" true 2>/dev/null; then
        echo "music-sync: $remote unreachable (skip)" >&2
        exit 0
      fi

      case $host_mode in
        seyruun)
          echo "music-sync: pushing music to $remote_music"
          rsync "''${rsync_opts[@]}" --delete "$local_music/" "$remote_music"

          if [[ -d $local_beets ]]; then
            mkdir -p "$staging"
            chmod 700 "$staging"
            rm -f "$staging/library.db" "$staging/state.pickle"
            if [[ -f $local_beets/library.db ]]; then
              # Online backup so Syncthing-free sync never copies a torn DB.
              sqlite3 "$local_beets/library.db" ".backup '$staging/library.db'"
              touch -r "$local_beets/library.db" "$staging/library.db"
            fi
            if [[ -f $local_beets/state.pickle ]]; then
              cp -p "$local_beets/state.pickle" "$staging/state.pickle"
            fi
            beets_files=()
            if [[ -f $staging/library.db ]]; then
              beets_files+=("$staging/library.db")
            fi
            if [[ -f $staging/state.pickle ]]; then
              beets_files+=("$staging/state.pickle")
            fi
            if (( ''${#beets_files[@]} > 0 )); then
              echo "music-sync: pushing beets-state to $remote_beets"
              # Files only + --no-perms: keep the remote share dir 0775.
              rsync "''${rsync_opts[@]}" --no-perms "''${beets_files[@]}" "$remote_beets"
            fi
          fi
          ;;
        oakhill)
          # Guard against missing/empty remote wiping the local mirror.
          if ! ssh "''${ssh_opts[@]}" "$remote" \
            "test -d ${remoteRoot}/music && find ${remoteRoot}/music -mindepth 1 -maxdepth 1 -print -quit | grep -q ." \
            2>/dev/null; then
            echo "music-sync: $remote music dir missing or empty (skip)" >&2
            exit 0
          fi
          echo "music-sync: pulling music from $remote_music"
          rsync "''${rsync_opts[@]}" --delete "$remote_music" "$local_music/"

          mkdir -p "$staging"
          chmod 700 "$staging"
          if rsync "''${rsync_opts[@]}" --delete "$remote_beets" "$staging/"; then
            if [[ -f $staging/library.db ]]; then
              if [[ "$(sqlite3 "$staging/library.db" 'PRAGMA integrity_check;')" != "ok" ]]; then
                echo "music-sync: pulled beets DB failed integrity check (skip)" >&2
                exit 1
              fi
              mkdir -p "$local_beets"
              cp "$staging/library.db" "$local_beets/.library.db.new"
              mv -f "$local_beets/.library.db.new" "$local_beets/library.db"
            fi
            if [[ -f $staging/state.pickle ]]; then
              mkdir -p "$local_beets"
              cp "$staging/state.pickle" "$local_beets/.state.pickle.new"
              mv -f "$local_beets/.state.pickle.new" "$local_beets/state.pickle"
            fi
          else
            echo "music-sync: remote beets-state missing (skip)" >&2
          fi
          ;;
        *)
          echo "music-sync: unsupported host $host_mode" >&2
          exit 1
          ;;
      esac

      echo "music-sync: done ($host_mode)"
    '';
  };
in
{
  home.packages = [ musicSync ];

  systemd.user.services.music-sync = {
    Unit = {
      Description = "Sync local music library with homelab";
      Wants = [ "network-online.target" ];
      After = [ "network-online.target" ];
      ConditionPathIsDirectory = localMusic;
    };
    Service = {
      Type = "oneshot";
      ExecStart = lib.getExe musicSync;
      Nice = 10;
      IOSchedulingClass = "best-effort";
      IOSchedulingPriority = 7;
    };
  };

  systemd.user.timers.music-sync = {
    Unit = {
      Description = "Periodic music sync with homelab";
    };
    Timer = {
      OnCalendar = "*:0/30";
      Persistent = true;
      RandomizedDelaySec = "3m";
    };
    Install = {
      WantedBy = [ "timers.target" ];
    };
  };
}
