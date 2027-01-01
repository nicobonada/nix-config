{
  programs.zathura = {
    enable = true;
    # Palette from Pollen's Zathura template (pollen-theme.rc, regenerated
    # on palette change). Removing the template in Pollen restores stock.
    extraConfig = "include pollen-theme.rc";
  };

  # Plugin desktops are NoDisplay; the generic org.pwmt.zathura.desktop
  # has no MimeType. xdg-open needs the mupdf handler.
  xdg.mimeApps.defaultApplications."application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
}
