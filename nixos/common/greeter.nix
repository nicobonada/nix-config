{ inputs, ... }:
{
  imports = [
    inputs.pollen.nixosModules.pollen-login
  ];

  # Pollen Login replaces noctalia-greeter. oo7 keyring unlock at sign-in
  # (oo7.nix enables the daemon; the module wires pam_oo7 into pollen-login).
  services.displayManager.pollen-login = {
    enable = true;
    keyring = "oo7";
  };
}
