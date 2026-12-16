{pkgs ? import <nixpkgs> {}, ...}: {
  koan = pkgs.callPackage ./koan {};
  osu-lazer-github = pkgs.callPackage ./osu-lazer-github {};
  osu-lazer-update = pkgs.callPackage ./osu-lazer-github/update.nix {};
  altkeeper = pkgs.callPackage ./altkeeper {};
  altkeeper-update = pkgs.callPackage ./altkeeper/update.nix {};
  iloader = pkgs.callPackage ./iloader {};
  iloader-update = pkgs.callPackage ./iloader/update.nix {};
}
