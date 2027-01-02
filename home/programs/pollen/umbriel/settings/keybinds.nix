# Shipped chords are written here. Leaving them out did not keep arrow focus.
#
# Not copied, because this file sets them to something else:
# Mod+Comma (settings), Mod+WheelUp/Down (workspace), Mod+Q (close, no repeat).
#
# This pin has no action for expel-only, center-all-visible-columns,
# reset-window-height, or shortcut inhibit.
let
  # Hardware keys should still work on the lock screen.
  locked = action: {
    inherit action;
    allow_when_locked = true;
  };
  wheel = action: {
    inherit action;
    cooldown_ms = 150;
  };
  # Numbers are workspace names since the 0.1 workspace rework; outputs here
  # stay dynamic, so position needs --index.
  workspaceBinds = builtins.listToAttrs (
    builtins.concatMap (n: [
      {
        name = "Mod+${toString n}";
        value = "workspace-switch --index ${toString n}";
      }
      {
        name = "Mod+Shift+${toString n}";
        value = "window-move-to-workspace --index ${toString n}";
      }
      {
        name = "Mod+KP_${toString n}";
        value = "workspace-switch --index ${toString n}";
      }
      {
        name = "Mod+Shift+KP_${toString n}";
        value = "window-move-to-workspace --index ${toString n}";
      }
    ]) (builtins.genList (i: i + 1) 9)
  );
in
{
  keybinds = workspaceBinds // {
    # Shipped focus. Shift+Left/Right move the column; Shift+Up/Down move the window.
    "Mod+Left" = "window-focus-left";
    "Mod+Right" = "window-focus-right";
    "Mod+Up" = "window-focus-up";
    "Mod+Down" = "window-focus-down";
    "Mod+H" = "window-focus-left";
    "Mod+J" = "window-focus-down";
    "Mod+K" = "window-focus-up";
    "Mod+L" = "window-focus-right";
    "Mod+Shift+Left" = "column-move-left";
    "Mod+Shift+Right" = "column-move-right";
    "Mod+Shift+Up" = "window-move-up";
    "Mod+Shift+Down" = "window-move-down";
    "Mod+Shift+H" = "column-move-left";
    "Mod+Shift+J" = "window-move-down";
    "Mod+Shift+K" = "window-move-up";
    "Mod+Shift+L" = "column-move-right";

    "Mod+Escape" = "session-quit";
    "Mod+F1" = "window-focus-next";
    "Mod+Period" = "window-consume-right";
    "Mod+R" = "window-cycle-primary-extent";
    "Mod+Shift+R" = "window-cycle-primary-extent-back";
    "Mod+F" = "window-toggle-fullscreen";
    "Mod+Shift+F" = "window-toggle-maximize";
    "Mod+M" = "window-toggle-maximize-to-edges";
    "Mod+T" = "window-toggle-floating";
    "Mod+P" = "window-toggle-pinned";
    "Mod+O" = {
      action = "overview-toggle";
      repeat = false;
    };

    # Bare Mod. Mod+D is unused.
    "Mod" = "spawn pollen-msg panel-toggle launcher";
    "Mod+N" = "spawn pollen-msg panel-toggle control-center";
    # Notes panel from the pollen/notes plugin (panel id in its plugin.toml).
    "Mod+Grave" = {
      action = "spawn pollen-msg panel-toggle pollen/notes:panel";
      repeat = false;
    };
    "Mod+Comma" = "spawn pollen-msg settings-toggle";
    "Mod+X" = "spawn pollen-msg panel-toggle session";
    "Mod+Semicolon" = "spawn pollen-msg panel-toggle launcher //";

    "XF86AudioRaiseVolume" = locked "spawn pollen-msg volume-up";
    "XF86AudioLowerVolume" = locked "spawn pollen-msg volume-down";
    "XF86AudioMute" = locked "spawn pollen-msg volume-mute-toggle";
    "XF86MonBrightnessUp" = locked "spawn pollen-msg brightness-up";
    "XF86MonBrightnessDown" = locked "spawn pollen-msg brightness-down";

    # Vertical strip: up is previous, down is next.
    "Mod+Page_Up" = "workspace-previous";
    "Mod+Page_Down" = "workspace-next";
    "Mod+Shift+Page_Up" = "workspace-move-up";
    "Mod+Shift+Page_Down" = "workspace-move-down";
    "Mod+Ctrl+Page_Up" = "window-move-to-workspace-previous";
    "Mod+Ctrl+Page_Down" = "window-move-to-workspace-next";

    # Replaces built-in wheel column focus.
    "Mod+WheelUp" = wheel "workspace-previous";
    "Mod+WheelDown" = wheel "workspace-next";
    "Mod+Ctrl+WheelUp" = wheel "window-move-to-workspace-previous";
    "Mod+Ctrl+WheelDown" = wheel "window-move-to-workspace-next";
    "Mod+WheelLeft" = "window-focus-left";
    "Mod+WheelRight" = "window-focus-right";
    "Mod+Shift+WheelUp" = "window-focus-left";
    "Mod+Shift+WheelDown" = "window-focus-right";

    "Mod+Home" = "column-focus-first";
    "Mod+End" = "column-focus-last";

    "Mod+Ctrl+Left" = "output-focus-left";
    "Mod+Ctrl+Down" = "output-focus-down";
    "Mod+Ctrl+Up" = "output-focus-up";
    "Mod+Ctrl+Right" = "output-focus-right";

    "Mod+Shift+Ctrl+Left" = "window-move-to-output-left";
    "Mod+Shift+Ctrl+Down" = "window-move-to-output-down";
    "Mod+Shift+Ctrl+Up" = "window-move-to-output-up";
    "Mod+Shift+Ctrl+Right" = "window-move-to-output-right";

    "Mod+BracketLeft" = "window-consume-or-expel-left";
    "Mod+BracketRight" = "window-consume-or-expel-right";

    "Mod+C" = "column-center";

    "Mod+Minus" = "window-modify-primary-extent -0.1";
    "Mod+Equal" = "window-modify-primary-extent 0.1";
    "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
    "Mod+Shift+Equal" = "window-modify-secondary-extent 0.1";

    "Mod+V" = "window-toggle-floating";
    "Mod+Shift+V" = "window-focus-switch-floating";

    "Mod+Q" = {
      action = "window-close";
      repeat = false;
    };
    # Alt+Tab style switcher: steps while held, selects on Mod release.
    "Mod+Tab" = {
      action = "window-switcher-hold";
      repeat = false;
    };
    "Mod+Shift+Tab" = {
      action = "window-switcher-hold reverse";
      repeat = false;
    };
    "Mod+Shift+Slash" = "cheatsheet-toggle";
    "Mod+Shift+P" = "dpms-off";
    # Mod+Escape stays the built-in quit.
    "Mod+Shift+E" = "session-quit";

    "Mod+Return" = "spawn kitty";
    "Mod+E" = "spawn luciole";
    # O is overview.
    "Mod+B" = "spawn helium-work";
    "Mod+Shift+B" = "spawn helium-personal";
    "Mod+Alt+B" = "spawn helium-scratch";
    "Mod+W" = "spawn kitten quick-access-terminal --instance-group vol wiremix";

    # Live annotation over running apps (replaces wayscriber).
    "Mod+A" = {
      action = "spawn pollen-msg annotate";
      repeat = false;
    };
    # Pollen has no focused-window bind here; screenshot-all covers fullscreen.
    "Mod+S" = "spawn pollen-msg screenshot-region";
    "Mod+Ctrl+S" = "spawn pollen-msg screenshot-all";
    "Print" = "spawn pollen-msg screenshot-region";
    "Ctrl+Print" = "spawn pollen-msg screenshot-all";
  };
}
