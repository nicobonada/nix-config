{
  inputs,
  pkgs,
  config,
  lib,
  ...
}:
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
    # to pkgs.noctalia). extraPackages wraps it with ddcutil on Noctalia's
    # own PATH, for external-monitor brightness under the systemd unit.
    # The python3 there is for the Phone Connect plugin: its bridge.py is
    # spawned as a bare `python3` and imports gi (PyGObject), which the
    # profile python3 (from opencode.nix) does not carry. Scoping it via
    # extraPackages keeps the interactive python3 unchanged.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
    extraPackages = [
      pkgs.ddcutil
      (pkgs.python3.withPackages (ps: [ ps.pygobject3 ]))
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
  # Home-manager's unit is After=graphical-session.target. This unit
  # is Before=graphical-session.target and After=
  # graphical-session-pre.target (Umbriel, the compositor) plus
  # sops-nix.service, so the session waits for Noctalia. Noctalia
  # then owns org.kde.StatusNotifierWatcher itself, and session tray
  # apps (services/session-tray.nix, ordered After=noctalia.service)
  # register against it.
  systemd.user.services.noctalia = {
    # Our Before=graphical-session.target ordering (so session apps
    # wait for the tray name) starts Noctalia concurrently with
    # Umbriel, before
    # Umbriel imports WAYLAND_DISPLAY into the user manager, so
    # plugin subprocesses inherit an env without it and e.g. Phone
    # Connect's `xdg-open` cannot launch Luciole on Wayland.
    # Umbriel's socket is wayland-0 on both seats (the same value it
    # imports during session start); update if that changes.
    Service.Environment = [ "WAYLAND_DISPLAY=wayland-0" ];
    Unit = {
      After = lib.mkForce [
        "graphical-session-pre.target"
        "sops-nix.service"
      ];
      Before = [ "graphical-session.target" ];
      Wants = [ "sops-nix.service" ];
    };
  };
}
