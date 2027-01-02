{ pkgs, ... }:
{
  # sufficient = security key *or* password. Mappings: home/configs/u2f_keys (HM).
  # Extra key: pamu2fcfg -n -o pam://nico -i pam://nico >> home/configs/u2f_keys
  # (-n is required: without it >> glues the username onto the previous options.)
  security.pam.u2f = {
    enable = true;
    control = "sufficient";
    settings = {
      cue = true;
      cue_prompt = "Touch your security key";
      # Host-independent so one u2f_keys file works on oakhill and seyruun.
      origin = "pam://nico";
      appid = "pam://nico";
    };
  };

  # After enroll, a local tap would otherwise stall remote SSH / user-session start.
  security.pam.services.sshd.u2fAuth = false;
  security.pam.services.systemd-user.u2fAuth = false;

  # FIDO reaches pam_u2f through the pollen-login PAM service (u2f is in
  # the default stack); password login still works as usual. The old
  # noctalia-greeter allow_empty_password setting has no pollen-login
  # equivalent — empty submit is the greeter's own concern now.

  services = {
    udev.packages = [ pkgs.yubikey-personalization ];
    pcscd.enable = true;
  };

  environment.systemPackages = with pkgs; [
    yubikey-manager
    yubioath-flutter
  ];
}
