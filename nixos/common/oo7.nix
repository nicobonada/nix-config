# Secret Service (org.freedesktop.secrets) via oo7, with PAM unlock via
# the login stack (the greetd service substacks login, so pam_oo7 runs at
# noctalia-greeter sign-in; Pollen keeps that greeter for now — pollen-login
# would need pam_oo7 policies of its own, pollen#17). Replaces the pass-backed
# provider: pass-secret-service decoded secrets as UTF-8 text and
# could not store binary ones (Noctalia's notification-history key);
# oo7 stores bytes natively. Keyring password should match the
# login password for PAM unlock; a FIDO-only login leaves it locked
# until `oo7-cli unlock`. Per-seat pass migration:
# scripts/oo7-migrate-pass.
{
  services.oo7.enable = true;
}
