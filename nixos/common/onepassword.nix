{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.programs._1password-gui;
in
{
  # Human desktop + CLI (Umbriel/Noctalia): setgid op, BrowserSupport, polkit owners.
  # Session polkit agent: Noctalia shell.polkit_agent (not polkit-gnome).
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "nico" ];
  };

  # Helium is not on 1Password's built-in Linux allowlist. BrowserSupport
  # matches the process basename (opt/helium/helium), not the profile
  # wrappers (helium-work / helium-personal / helium-scratch). Mode 0755
  # is required. Restart 1Password after this file lands.
  # https://support.1password.com/additional-browsers/
  environment.etc."1password/custom_allowed_browsers" = {
    text = ''
      helium
    '';
    mode = "0755";
  };

  # Match #537630 / official after-install.sh: dedicated group + setgid so the
  # desktop can verify MCP peers via SO_PEERCRED. Without this, logs show:
  #   Rejecting MCP connection: Linux peer effective GID check failed
  # GID >1000 required (same rule as onepassword / onepassword-cli). Matches
  # the GID upstream picked in NixOS/nixpkgs#565408 (still unmerged; was
  # #537630). Local stand-in until it lands.
  users.groups.onepassword-mcp.gid = 31003;

  security.wrappers."1password-mcp" = {
    source = "${cfg.package}/share/1password/1password-mcp";
    owner = "root";
    group = "onepassword-mcp";
    setuid = false;
    setgid = true;
  };
}
