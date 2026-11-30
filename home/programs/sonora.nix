{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  sonora = inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # Binary's native `completions fish` runs headless - generate at
  # build time. clap's fish output never disables default file
  # completion, so silence files for the whole command, then re-enable
  # them for the subcommands that take files/links. Upstream 0.51+
  # ships stock completions too; hiPrio lets ours win the
  # home-manager-path buildEnv collision (flake pin exists so the
  # binary hits sonora.cachix.org).
  fishCompletions = pkgs.runCommand "sonora-fish-completions" { } ''
    mkdir -p $out/share/fish/vendor_completions.d
    {
      echo 'complete -c sonora -f'
      ${lib.getExe sonora} completions fish
      echo "complete -c sonora -n '__fish_sonora_using_subcommand add' -F"
      echo "complete -c sonora -n '__fish_sonora_using_subcommand play' -F"
      echo "complete -c sonora -n '__fish_sonora_using_subcommand play-next' -F"
    } > $out/share/fish/vendor_completions.d/sonora.fish
  '';
in
{
  # Author's module: wraps the package and merges programs.sonora.settings
  # into ~/.config/sonora/settings.json on switch/launch. Server
  # connections stay in-app; passwords do not belong in this repo.
  imports = [ inputs.sonora.homeModules.default ];

  programs.sonora = {
    enable = true;
    # Flake pin so the binary hits sonora.cachix.org (as noctalia above).
    package = sonora;
  };

  home.packages = [ (lib.hiPrio fishCompletions) ];
}
