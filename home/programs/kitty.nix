{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.kitty = {
    enable = true;

    settings = {
      shell = "${lib.getExe pkgs.fish}";
      enable_audio_bell = "no";
      tab_bar_style = "powerline";
      cursor_blink_interval = 0;

      # Close the window when the child process (usually the shell) exits
      close_on_child_death = "yes";

      scrollback_pager_history_size = 20; # size is in MB

      window_margin_width = 1;

      # Umbriel sizes a new column from this when no extent fraction is set.
      # Remembering the last size would replay whatever width the compositor used.
      # 95 cells: room to spare for wide TUIs (opencode, yazi), not a
      # fit-to-editor calculation.
      remember_window_size = "no";
      initial_window_width = "95c";

      background_opacity = 0.65;
      background_blur = 1;
    };

    themeFile = "kanagawabones";
    font.name = "Comic Code Ligatures";
    font.size = 11;

    # Noctalia's built-in kitty template renders the wallpaper palette to
    # ~/.config/kitty/themes/noctalia.conf and manages this include (added
    # by its apply hook when missing). Last include wins, so when the
    # template is disabled or not yet rendered, kanagawabones still applies.
    extraConfig = ''
      include themes/noctalia.conf

      # this is to stop other random fonts from taking over the symbols
      symbol_map U+E5FA-U+E6B7 Symbols Nerd Font
      symbol_map U+E700-U+E8EF Symbols Nerd Font
      symbol_map U+ED00-U+F2FF Symbols Nerd Font
      symbol_map U+E200-U+E2A9 Symbols Nerd Font
      symbol_map U+F0001-U+F1AF0 Symbols Nerd Font
      symbol_map U+E300-U+E3E3 Symbols Nerd Font
      symbol_map U+F400-U+F533,U+2665,U+26A1 Symbols Nerd Font
      symbol_map U+E0A0-U+E0A2,U+E0B0-U+E0B3 Symbols Nerd Font
      symbol_map U+E0A3,U+E0B4-U+E0C8,U+E0CA,U+E0CC-U+E0D7 Symbols Nerd Font
      symbol_map U+23FB-U+23FE,U+2B58 Symbols Nerd Font
      symbol_map U+F300-U+F381 Symbols Nerd Font
      symbol_map U+E000-U+E00A Symbols Nerd Font
      symbol_map U+EA60-U+EC1E Symbols Nerd Font
      symbol_map U+276C-U+2771,U+2500-U+259F,U+EE00-U+EE0B Symbols Nerd Font
    '';
  };

  # The writable copy from the hook below is what HM meets on the next
  # switch, and its content no longer matches the store (regenerated store
  # paths, the noctalia include). HM then refuses to clobber it, so drop a
  # stale copy first and let linkGeneration relink it.
  home.activation.kittyConfDropStale = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    cfg="${config.home.homeDirectory}/.config/kitty/kitty.conf"
    src="${config.home.file."${config.home.homeDirectory}/.config/kitty/kitty.conf".source}"
    if [[ -f $cfg && ! -L $cfg ]] && ! cmp -s "$cfg" "$src"; then
      rm -f "$cfg"
    fi
  '';

  # Noctalia's kitty template hook writes through kitty.conf (it appends or
  # removes the theme include and touches the file). HM links kitty.conf
  # read-only into the store, which would fail the hook's `touch`, so keep
  # a user-owned copy in its place (same pattern as sshConfigMode).
  home.activation.kittyConfWritable = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    cfg="${config.home.homeDirectory}/.config/kitty/kitty.conf"
    if [[ -L $cfg ]]; then
      real=$(readlink -f "$cfg")
      rm -f "$cfg"
      cp -f "$real" "$cfg"
      chmod u+w "$cfg"
    fi
  '';
}
