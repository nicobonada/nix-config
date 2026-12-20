# padctl daemon: grabs the Raiju V3 Pro's hidraw node and presents a
# virtual Sony DualSense (054c:0ce6) via uinput, so the touchpad click
# reaches games that support DualSense (PoE2 skill wheel) without Steam
# Input. Unit mirrors upstream's generated user service. Device configs
# come from the wrapped package (pkgs/padctl.nix) because upstream's
# flake package ships none and the builtin dir is /usr/share/padctl.
# No SupplementaryGroups: a --user service cannot apply it (upstream
# aborts startup with status=216/GROUP). Access comes from the NixOS
# input group + udev GROUP="input"/uaccess rules in gaming.nix.
{ custom, ... }:
{
  systemd.user.services.padctl = {
    Unit = {
      Description = "padctl gamepad compatibility daemon";
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${custom.padctl}/bin/padctl --config-dir ${custom.padctl}/share/padctl/devices";
      Restart = "on-failure";
      RestartSec = 3;
      StateDirectory = "padctl";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
