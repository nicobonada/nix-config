{ inputs, ... }:
{
  # Settings-only via Pollen's HM module: the package comes from
  # nixos/common/pollen.nix, like Desktop.
  imports = [ inputs.pollen.homeModules.luciole ];

  programs.luciole = {
    enable = true;
    package = null;
  };

  xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
}
