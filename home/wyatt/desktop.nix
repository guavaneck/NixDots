{pkgs, ...}: {
  imports = [
    ./global
    ./colorschemes/coding.nix
    ./features/desktop/swayfx
    ./features/desktop/common
    ./features/cli
    ./features/nixvim
    ./features/yazi.nix
    ./features/wallpaper.nix
  ];

  wallpaper = pkgs.wallpapers.black;
}
