{
  config,
  pkgs,
  lib,
  ...
}:
{
  services = {
    mpd = {
      enable = true;
      # Local library synced to homelab by music-sync; playback never
      # stalls when Wi-Fi/tailscale drops.
      musicDirectory = "${config.home.homeDirectory}/music";
      network.listenAddress = "any";
      enableSessionVariables = false; # MPD_HOST doesn't support "any"

      extraConfig = ''
        zeroconf_enabled "yes"

        audio_output {
          type "pipewire"
          name "Pipewire Sound Server"
        }

        replaygain "album"
        replaygain_preamp "0"
        replaygain_missing_preamp "-6"
      '';
    };

    # useLocal was removed. Unset host/port/network, so this follows local MPD.
    mpd-mpris.enable = true;
  };

  programs.ncmpcpp = {
    enable = true;
    settings = {
      progressbar_look = "->-";
      user_interface = "alternative";
      space_add_mode = "always_add";
      external_editor = "nvim";
      browser_display_mode = "columns";
    };
  };

  home.packages = with pkgs; [
    mpc
    mpd-notification
  ];

  xdg.configFile."mpd-notification.conf".text = ''
    music-dir = ${config.services.mpd.musicDirectory}
  '';

  systemd.user.services.mpd-notification = {
    Unit = {
      Description = "MPD Notification";
      Requires = "dbus.socket";
      PartOf = "graphical-session.target";
      After = [
        "mpd.service"
        "network.target"
        "network-online.target"
        "graphical-session.target"
      ];
    };

    Service = {
      Type = "notify";
      Restart = "on-failure";
      ExecStart = "${lib.getExe pkgs.mpd-notification}";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
