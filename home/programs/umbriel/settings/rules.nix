{ host }:
let
  monitors = import ../monitors.nix;
  # The seat's main display, used for games and work browsing. oakhill's
  # primary is the LG ultrawide; seyruun has no ultrawide, so it is the
  # VG258.
  mainOutput = if host == "seyruun" then monitors.asus else monitors.lg;
in
{
  # Keep notification toasts out of screenshots, recordings, and screen
  # shares. They stay visible locally.
  layer_rule = [
    {
      match.namespace = "^noctalia-notification$";
      block_capture = true;
    }
  ];

  # No backdrop or xray key. Layer blur stays off.
  window_rule = [
    # Blur what is behind the window instead of a cached backdrop.
    {
      blur = true;
      blur_optimized = false;
    }

    {
      match.app_id = "^(steam_app_[0-9]+|gamescope)$";
      # Opening placement. Proton often has no app-id on the first configure,
      # and Umbriel does not replay opening settings when the id arrives.
      default_output = mainOutput;
      # Proton/Xwayland clients rarely declare an opaque region, so Umbriel
      # would add a blur node here; that vetoes direct scanout and forces a
      # full-output blur + composite every frame. No blur keeps an opaque
      # fullscreen game eligible for scanout.
      blur = false;
    }

    {
      match.app_id = "^helium-personal$";
      match.at_startup = true;
      default_output = monitors.asus;
    }

    {
      match.app_id = "^helium-work$";
      match.at_startup = true;
      default_output = mainOutput;
    }

    # No global default_extent_fraction, so a new column takes the client's
    # first width. Helium commits its minimum (~512). Open at 70% instead.
    {
      match.app_id = [
        "^helium-work$"
        "^helium-personal$"
        "^helium-scratch$"
      ];
      default_scrolling_extent = 0.7;
    }

    {
      match.title = "^MikuLogiS\\+$";
      default_fullscreen = false;
    }

    # Skyrim's Xwayland window stays tiled. Opening fullscreen settles on
    # the first title; Proton's app id often arrives after that and is
    # not replayed, so match the title the window already has.
    {
      match.title = "^Skyrim Special Edition$";
      default_fullscreen = true;
    }

    {
      match.app_id = "^steam$";
      match.title = "^notificationtoasts_[0-9]+_desktop$";
      default_floating = true;
      default_position = {
        x = 10;
        y = 10;
        anchor = "bottom_right";
      };
    }

    {
      match.app_id = "^dev\\.noctalia\\.Noctalia\\.Settings$";
      default_floating = true;
      default_floating_size_px = {
        width = 1080;
        height = 920;
      };
    }

    # Last, so it beats the catch-all above for any app. A fullscreen client
    # Umbriel does not blur stays one scene entry: direct scanout survives
    # instead of a full-output composite plus a blur nobody can see.
    {
      match.is_fullscreen = true;
      blur = false;
    }
  ];
}
