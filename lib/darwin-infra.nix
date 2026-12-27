# Shared Darwin infrastructure — imported by modules/hosts/*.nix (Darwin hosts).
# The root parameter anchors path resolution to the repository root.
{
  inputs,
  config,
  root,
}: let
  inherit (inputs) darwin home-manager nix-homebrew secrets sops-nix;

  # Homebrew tap wiring — shared across all Darwin hosts
  homebrewModule = {
    config,
    pkgs,
    ...
  }: let
    # WORKAROUND(nix-homebrew): Homebrew's offline Sigstore bottle attestation
    # verifier (CVE-2026-33210) requires json >= 2.19.2 (for allow_duplicate_key:
    # false). Upstream portable Ruby 4.0.10 bundles json 3.1.0, whereas
    # nix-homebrew replaces it with nixpkgs' vanilla ruby_4_0 (json 2.18.3) and
    # only injects fiddle into vendor/bundle/bundler/setup.rb. Build the json gem
    # pinned in brew-src's Gemfile.lock against pkgs.ruby_4_0 and unshift it in
    # bundler/setup.rb so full bottle attestation verification stays enabled.
    # Remove once nixpkgs' ruby_4_0 ships json >= 2.19.2 or nix-homebrew injects
    # a patched json gem.
    brewRuby = pkgs.ruby_4_0;
    brewJsonGem = pkgs.buildRubyGem {
      ruby = brewRuby;
      gemName = "json";
      version = "3.3.2";
      type = "gem";
      source = {
        remotes = ["https://rubygems.org"];
        sha256 = "c0bb984ea82012f44b89384d10769b0898030c1068acc5f1cd1b4f2d7ff17759";
      };
    };
    brewSrc = pkgs.runCommandLocal "brew-src" {} ''
      cp -r "${inputs.nix-homebrew.inputs.brew-src}" "$out"
      bundler_setup_rb="$out/Library/Homebrew/vendor/bundle/bundler/setup.rb"
      chmod u+w "$out/Library/Homebrew/vendor/bundle/bundler" "$bundler_setup_rb"
      printf '$:.unshift "%s"\n' "${brewJsonGem}/${brewRuby.gemPath}/gems/json-${brewJsonGem.version}/lib" >> "$bundler_setup_rb"
    '';
  in {
    nix-homebrew = {
      enable = true;
      package = brewSrc;
      enableRosetta = true;
      user = config.my.username;
      taps = {
        "homebrew/homebrew-core" = inputs.homebrew-core;
        "homebrew/homebrew-cask" = inputs.homebrew-cask;
        "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
        "nikitabobko/homebrew-tap" = inputs.homebrew-nikitabobko;
        "sst/homebrew-tap" = inputs.homebrew-sst;
        "steipete/homebrew-tap" = inputs.homebrew-steipete;
        "facebook/homebrew-fb" = inputs.homebrew-facebook-fb;
        "rjyo/homebrew-moshi" = inputs.homebrew-rjyo;
      };
      mutableTaps = false;
    };
  };

  darwinOptionsModule = import ./my-options-module.nix;

  # deferredModule fragments contributed by feature modules
  deferredDarwinModules = builtins.attrValues config.my.modules.darwin;
  deferredHmModules = builtins.attrValues config.my.modules.home-manager;

  # Common Darwin modules included in every Darwin system configuration
  commonModules =
    [
      darwinOptionsModule
      secrets.nixosModules.soft-secrets
      sops-nix.darwinModules.sops
      nix-homebrew.darwinModules.nix-homebrew
      homebrewModule
      home-manager.darwinModules.home-manager
    ]
    ++ deferredDarwinModules;

  mkDarwinSystem = {
    hostname,
    isWorkstation ? true,
    extraModules ? [],
    system ? "aarch64-darwin",
  }: let
    allPkgs = import ./mkPkgs.nix {inherit inputs system;};
  in
    darwin.lib.darwinSystem {
      inherit system;
      inherit (allPkgs) pkgs;
      specialArgs = {
        inherit (allPkgs) pkgsUnstable pkgsStable pkgsFredTesting pkgsFredUnstable;
      };
      modules =
        commonModules
        ++ [
          {
            my.hostName = hostname;
            my.isWorkstation = isWorkstation;
          }
          (root + "/modules/darwin/${hostname}")
        ]
        ++ extraModules;
    };
in {
  inherit commonModules deferredHmModules mkDarwinSystem;
}
