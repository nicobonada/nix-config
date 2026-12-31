{ ... }:
{
  imports = [
    ./idle-inhibit.nix
    ./kdeconnect.nix
    ./mpd.nix
    ./music-sync.nix
    ./path-mirror.nix
    ./secret-tools.nix
    ./pipewire.nix
    ./session-tray.nix
    ./status-notifier-watcher.nix
    ./trilium-server.nix
  ];
}
