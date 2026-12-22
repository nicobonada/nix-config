# CachyOS kernel for both hosts (xddxdd/nix-cachyos-kernel).
#
# Generic `latest` tuning (no x86-64-v3/-lto suffix): upstream Hydra
# only cache-builds the generic-tuning kernels and their matching
# zfs_cachyos modules. The -x86_64-v3 variants (LTO or not) have no
# cached ZFS module, which would force a local ZFS compile on oakhill
# at every kernel bump; the generic packages substitute fully.
#
# The pinned overlay uses the cachyos flake's own nixpkgs revision,
# which is what Hydra built the cached kernels against; the default
# overlay would likely miss the cache and compile the kernel locally.
# The lantian substituter/key in default.nix must be live (stage-A
# switch) before this takes effect.
#
# Bump: `nix flake lock --update-input nix-cachyos-kernel` moves to
# the next cached release-branch build. Rollback: drop this module
# (and oakhill's boot.zfs.package line), or boot the prior generation.
# LTO variant, if ever wanted: linuxPackages-cachyos-latest-lto
# (generic tuning, also fully cached incl. ZFS).
{
  pkgs,
  inputs,
  ...
}:
{
  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
  ];

  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
}
