{ inputs, pkgs, ... }:
let
  discordPkgs = import inputs.discord-nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  home.packages = [ discordPkgs.discord ];
}
