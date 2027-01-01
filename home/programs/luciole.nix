{ ... }:
{
  # Luciole itself comes from Pollen's system packages (nixos/common/pollen.nix);
  # only the default file-manager app is set here.
  xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
}
