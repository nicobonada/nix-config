{
  pkgs,
  ...
}:
let
  # qt6ct wants the size in the same quoted string as the family.
  qtFonts = {
    fixed = ''"Comic Code Ligatures,12"'';
    general = ''"Inter,12"'';
  };
in
{
  # Fonts only. No theme engine: kitty themes itself (kanagawabones) and
  # GTK/Qt run stock Adwaita/Fusion with the fonts below.
  fonts.fontconfig = {
    enable = true;
    # CSS generics / browsers (GTK/Qt use these families directly).
    defaultFonts = {
      sansSerif = [ "Inter" ];
      serif = [ "Source Serif 4" ];
      monospace = [ "Comic Code Ligatures" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  home.packages = with pkgs; [
    font-awesome_5
    comic-neue
    # Explicit install so pickers (LibreOffice, etc.) list it.
    source-serif
    # Explicit install so Typst / pickers list it.
    inter
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-color-emoji
  ];

  # GTK interface font (written to gtk-3.0/gtk-4.0 settings.ini).
  gtk = {
    enable = true;
    font = {
      name = "Inter";
      size = 12;
    };
  };

  # Fusion is Qt's built-in style (qt6ct's own fallback). Set it so a
  # stale qt6ct.conf cannot bring Kvantum back. Do not set qt.style.name:
  # that exports QT_STYLE_OVERRIDE, which is what pinned this session to
  # Kvantum.
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    qt5ctSettings = {
      Appearance.style = "Fusion";
      Fonts = qtFonts;
    };
    qt6ctSettings = {
      Appearance.style = "Fusion";
      Fonts = qtFonts;
    };
  };
}
