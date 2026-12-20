{ pkgs, ... }:
{
  imports = [
    ./idle-inhibit.nix
    ./mpd.nix
    ./music-sync.nix
    ./padctl.nix
    ./pass-secret-service.nix
    ./path-mirror.nix
    ./pipewire.nix
    ./session-tray.nix
    ./status-notifier-watcher.nix
    ./trilium-server.nix
  ];

  services = {
    kdeconnect.enable = true;
  };

  # Phone Connect lists devices with `gdbus`. kdeconnect ships the daemon
  # and CLI only; without glib on PATH the widget stays on "No devices".
  home.packages = [ pkgs.glib ];
}
