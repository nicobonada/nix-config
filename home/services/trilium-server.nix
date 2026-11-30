{ pkgs, ... }:
{
  imports = [ ../modules/trilium-server.nix ];

  services.trilium-server = {
    enable = true;
    package = pkgs.trilium-server;
    # 37841: desktop Electron already uses 37840 for MCP.
    port = 37841;
    sync.serverHost = "https://nico-notes.pikapod.net";
    bootstrap.enable = true;
  };
}
