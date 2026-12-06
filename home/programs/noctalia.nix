{
  inputs,
  pkgs,
  config,
  lib,
  ...
}:
let
  # Noctalia owns org.freedesktop.ScreenSaver and keeps inhibit cookies in
  # memory. Restarting it drops wayland-pipewire-idle-inhibit's cookie, and
  # that service only takes a new one on a playback transition, so idle
  # actions fire during playback. Wait for the new instance to claim the
  # name, then restart the inhibitor so it re-takes the cookie.
  restartIdleInhibit = pkgs.writeShellApplication {
    name = "noctalia-restart-idle-inhibit";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.systemd
    ];
    text = ''
      for _ in {1..50}; do
        if busctl --user status org.freedesktop.ScreenSaver >/dev/null 2>&1; then
          break
        fi
        sleep 0.1
      done
      systemctl --user try-restart wayland-pipewire-idle-inhibit.service || true
    '';
  };
in
{
  # Age key is set in nico.nix so CalDAV still decrypts if trilium
  # bootstrap is off.
  sops.secrets."noctalia/caldav_password" = {
    sopsFile = ../../secrets/noctalia.yaml;
  };

  # Upstream module (not home-manager's): it ships extraPackages, which
  # HM's copy lacks, and disables both HM module paths itself.
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # Flake pin so the binary hits noctalia.cachix.org (module defaults
    # to pkgs.noctalia). extraPackages wraps it with those tools on
    # Noctalia's own PATH: ddcutil for external-monitor brightness under
    # the systemd unit, matugen for the Wallpaper Deck plugin.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
    extraPackages = [
      pkgs.ddcutil
      pkgs.matugen
    ];
    settings = {
      # ddcutil support is opt-in; the binary itself reaches Noctalia
      # via extraPackages above.
      brightness.enable_ddcutil = true;
      idle = {
        behavior_order = [
          "lock"
          "screen-off"
          "suspend"
        ];
        behavior = {
          lock = {
            timeout = 300; # 5 min
            action = "lock";
            enabled = true;
          };
          screen-off = {
            timeout = 450; # 7.5 min
            action = "screen_off";
            enabled = true;
          };
          suspend = {
            timeout = 600; # 10 min
            action = "lock_and_suspend";
            enabled = true;
          };
        };
      };
      calendar = {
        enabled = true;
        refresh_minutes = 15;
        account.fastmail = {
          type = "caldav";
          name = "Fastmail";
          provider = "custom";
          # Fastmail's advertised host root 404s on PROPFIND; /dav/ is the
          # discovery root (current-user-principal lives under it).
          server_url = "https://caldav.fastmail.com/dav/";
          username = "nico@bonada.ca";
          calendars = [ ];
          credential_source = "file";
          password_file = config.sops.secrets."noctalia/caldav_password".path;
        };
      };
      # Noctalia appends .png itself.
      shell.screenshot = {
        directory = "~/Pictures/Screenshots";
        filename_pattern = "Screenshot from %Y-%m-%d %H-%M-%S";
      };
    };
  };

  # Calendar password_file is the sops-nix decrypt path.
  # home-manager's unit is Type=simple and After=graphical-session.target.
  # The tray name belongs to status-notifier-watcher.service, which is
  # Type=dbus, so it is active only once the name is owned. This unit is
  # Before=graphical-session.target and After= that service, so the
  # session waits. Noctalia then registers as a host, and a bar restart
  # leaves the name in place.
  systemd.user.services.noctalia = {
    # Stopgap until rafaelrc7/wayland-pipewire-idle-inhibit#36 lands.
    Service.ExecStartPost = [ "${restartIdleInhibit}/bin/noctalia-restart-idle-inhibit" ];
    Unit = {
      After = lib.mkForce [
        "graphical-session-pre.target"
        "sops-nix.service"
        "status-notifier-watcher.service"
      ];
      Before = [ "graphical-session.target" ];
      Wants = [
        "sops-nix.service"
        "status-notifier-watcher.service"
      ];
    };
  };
}
