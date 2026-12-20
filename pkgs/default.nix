# Custom packages for this flake (not nixpkgs).
# Passed as `custom` from flake.nix (NixOS specialArgs, HM extraSpecialArgs).
{
  pkgs,
  padctlUpstream,
  padctlSrc,
}:
let
  call = pkgs.callPackage;
in
rec {
  nix-pkgs-browse = call ./nix-pkgs-browse { };
  path-mirror = call ./path-mirror { };
  status-notifier-watcher = call ./status-notifier-watcher { };

  # Steam compat tool: gamemoderun in front of the last protonup-rs Proton.
  proton-gamemode = call ./proton-gamemode.nix { };

  # Upstream flake binary + device configs + udev rules (see padctl.nix).
  padctl = call ./padctl.nix { inherit padctlSrc padctlUpstream; };

  # Factory: module supplies baseUrl / hub / passwordFile / …
  trilium-server-bootstrap = call ./trilium-server-bootstrap { };
}
