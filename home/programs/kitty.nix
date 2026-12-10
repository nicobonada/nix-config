{
  config,
  ...
}:
{
  # Only for the kitty package and the fish shell integration. The config
  # file is home/configs/kitty.conf, linked below, so settings and
  # extraConfig set here would be ignored.
  programs.kitty.enable = true;

  # Noctalia's kitty template edits kitty.conf (it adds or removes the
  # `include themes/noctalia.conf` line and touches the file), so it cannot
  # be a read-only store link. Link the plain file from the checkout. The
  # path is absolute on purpose: a relative one would point at the flake's
  # store copy. force lets HM replace the regular file that the earlier
  # writable-copy setup left in place.
  xdg.configFile."kitty/kitty.conf" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/src/nix-config/home/configs/kitty.conf";
    force = true;
  };
}
