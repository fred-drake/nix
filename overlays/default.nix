{inputs, ...}: _final: prev: {
  # Pin woodpecker-agent to the rev frozen in flake input
  # nixpkgs-woodpecker-agent so it stays in lockstep with the server
  # image pinned in apps/fetcher/containers.toml. See
  # .claude/skills/woodpecker-upgrade/SKILL.md before bumping.
  inherit (inputs.nixpkgs-woodpecker-agent.legacyPackages.${prev.stdenv.hostPlatform.system}) woodpecker-agent;

  # WORKAROUND(devenv): nixpkgs' devenv 2.4.0 builds its pinned cachix/nix 2.35
  # fork via nixVersions.nixComponents_git, which nixpkgs bumped to libgit2_2
  # (2.0.0) for Nix 2.37. Nix 2.35 still targets the libgit2 1.x API, so
  # nix-fetchers-2.35 fails to compile against libgit2 2.0.0. Pin devenv's
  # nixComponents_git scope back to libgit2 1.x until upstream nixpkgs switches
  # devenv off nixComponents_git or updates devenv's Nix fork for libgit2 2.0.
  devenv =
    if prev.nixVersions ? nixComponents_git
    then
      prev.devenv.override {
        nixVersions =
          prev.nixVersions
          // {
            nixComponents_git = prev.nixVersions.nixComponents_git.overrideScope (_: _: {
              inherit (prev) libgit2;
            });
          };
      }
    else prev.devenv;

  # WORKAROUND(gfxstream): nixpkgs bumped Darwin's default stdenv to Clang 23,
  # which treats -Wincompatible-pointer-types as a hard error. gfxstream 0.1.2's
  # Objective-C EGL backend (MacNative.m) passes IOSurfaceRef* where
  # IOSurfaceGetWidth/IOSurfaceGetHeight/CGLTexImageIOSurface2D expect
  # IOSurfaceRef, failing the Darwin build (blocking podman via krunkit ->
  # libkrun-efi -> rutabaga_gfx). Remove once upstream nixpkgs fixes gfxstream
  # on Darwin with Clang 23.
  gfxstream =
    if prev.stdenv.hostPlatform.isDarwin
    then
      prev.gfxstream.overrideAttrs (old: {
        env =
          (old.env or {})
          // {
            NIX_CFLAGS_COMPILE = prev.lib.concatStringsSep " " (prev.lib.filter (s: s != "") [
              (old.env.NIX_CFLAGS_COMPILE or "")
              "-Wno-error=incompatible-pointer-types"
            ]);
          };
      })
    else prev.gfxstream;

  # WORKAROUND(television): television 0.15.9's build.rs writes its generated
  # manpage to out_dir.ancestors().nth(4)/assets/tv.1, which no longer lands at
  # target/<cargoShortTarget>/assets/tv.1 under Cargo 1.100, breaking nixpkgs'
  # postInstall installManPage call. Install the pre-generated v0.15.9 man/tv.1
  # from the source tree instead. Remove once upstream nixpkgs fixes
  # television's manpage path.
  television = prev.television.overrideAttrs (old: {
    postInstall =
      prev.lib.replaceStrings
      ["installManPage target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1"]
      ["installManPage man/tv.1"]
      (old.postInstall or "");
  });

  # WORKAROUND(zig_0_16): nixpkgs bumped Darwin's default stdenv to Clang 23,
  # which treats -Wincompatible-pointer-types as a hard error. Zig 0.16.0's
  # generated stage2 bootstrap C (zig2.c) passes uintptr_t* (unsigned long*)
  # where stage1/zig.h expects uint64_t* (unsigned long long*), failing the
  # Darwin build. Remove once upstream nixpkgs fixes zig_0_16 on Darwin or
  # herdr upgrades past Zig 0.16.
  zig_0_16 =
    if prev.stdenv.hostPlatform.isDarwin
    then
      prev.zig_0_16.overrideAttrs (old: {
        env =
          (old.env or {})
          // {
            NIX_CFLAGS_COMPILE = prev.lib.concatStringsSep " " (prev.lib.filter (s: s != "") [
              (old.env.NIX_CFLAGS_COMPILE or "")
              "-Wno-error=incompatible-pointer-types"
            ]);
          };
      })
    else prev.zig_0_16;

  spotify =
    if prev.stdenv.hostPlatform.isDarwin
    then
      prev.spotify.overrideAttrs (_: {
        src = prev.fetchurl {
          url = "https://download.scdn.co/SpotifyARM64.dmg";
          sha256 = "sha256-iFLqFQXKPkeCHfzB6hshbZDWjumKN2u4Bj7lvl8waUY=";
        };
      })
    else prev.spotify;
}
