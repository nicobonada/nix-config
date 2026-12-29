# libsecret CLI tools (secret-tool, lssecret) for talking to the
# Secret Service provider (oo7, nixos/common/oo7.nix). The old
# pass/GPG stack that served org.freedesktop.secrets from the pass
# store is gone: the store held only the items migrated to rosec,
# and pass-secret-service could not store binary secrets.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    libsecret
    lssecret
  ];
}
