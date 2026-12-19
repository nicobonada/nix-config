{ custom, ... }:
{
  # Ad-hoc one-shot rsync. Seat music sync lives in music-sync.nix.
  home.packages = [ custom.path-mirror ];
}
