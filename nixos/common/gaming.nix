{
  config,
  custom,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.gaming;
in
{
  options.gaming = {
    enable = lib.mkEnableOption "gaming";
  };

  config = lib.mkIf cfg.enable {
    hardware.steam-hardware.enable = true;
    programs.steam.enable = true;
    programs.steam.extraCompatPackages = [ custom.proton-gamemode ];

    programs.gamemode.enable = true;
    # "input" lets the padctl user service open hidraw/uinput/uhid nodes
    # (udev rules below grant GROUP="input"; no SupplementaryGroups on
    # the user unit — upstream aborts startup with it).
    users.extraUsers.nico.extraGroups = [
      "gamemode"
      "input"
    ];

    # padctl virtual pads need uinput; UHID is for native HID profiles.
    boot.kernelModules = [
      "uinput"
      "uhid"
    ];

    # Authorize the generic pkexec fallback for GameMode store helpers.
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id != "org.freedesktop.policykit.exec" ||
            !subject.isInGroup("gamemode")) {
          return polkit.Result.NOT_HANDLED;
        }
        var program = action.lookup("program") || "";
        var helper = new RegExp("^/nix/store/[a-z0-9]{32}-gamemode-[^/]+/libexec/(cpugovctl|cpucorectl|gpuclockctl|procsysctl)$");
        if (helper.test(program)) {
          return polkit.Result.YES;
        }
      });
    '';

    programs.gamescope = {
      enable = true;
      capSysNice = false;
    };

    services.flatpak.enable = true; # for Hytale

    # Raiju V3 Pro PIDs: 1024 wired, 1026 PS/Wireless dongle, 1027 PC wireless.
    # hidraw TAG+=uaccess must be set before 70-uaccess. extraRules is 99-local
    # and is too late, so the tag stuck without an ACL.
    services.udev.packages = [
      (pkgs.writeTextFile {
        name = "raiju-udev-rules";
        destination = "/etc/udev/rules.d/60-raiju.rules";
        text = ''
          KERNEL=="hidraw*", ATTRS{idVendor}=="1532", ATTRS{idProduct}=="1024|1026|1027", MODE="0660", TAG+="uaccess"
        '';
      })
      # padctl: ships etc/udev/rules.d/60-padctl.rules (uinput/uhid and
      # the physical event node). See pkgs/padctl.nix.
      custom.padctl
    ];
    services.udev.extraRules = /* udev */ ''
      # Clickable pad enumerates as an external libinput touchpad.
      ACTION=="add|change", SUBSYSTEM=="input", KERNEL=="event*", ATTRS{idVendor}=="1532", ATTRS{idProduct}=="1024|1026|1027", ENV{ID_INPUT_TOUCHPAD}=="1", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    '';

    environment.systemPackages = with pkgs; [
      dualsensectl
      protonup-rs

      pulseaudio # steam seems to rely on pactl being available
    ];
  };
}
