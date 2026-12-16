{inputs, pkgs, ...}: let
  system = pkgs.stdenv.hostPlatform.system;
in {
  imports = [
    ./desktop.nix
    ./features/games/deadlock.nix
  ];

  output = "DP-1";
  display = "2560x1440@180.002Hz";

  # Keep middle-click events without pasting the primary selection.
  wayland.windowManager.sway.extraConfig = ''
    primary_selection disabled
  '';
  programs.firefox.profiles.wyatt.settings."middlemouse.paste" = false;
  gtk.gtk3.extraConfig.gtk-enable-primary-paste = false;
  gtk.gtk4.extraConfig.gtk-enable-primary-paste = false;

  home = {
    username = "rokakaka";

    packages = with pkgs; [
      koan
      osu-lazer-github
      easyeffects
      kicad
      # WebUSB for tablet firmware flashing.
      chromium
      inputs.terax.packages.${system}.terax
      inputs.lmstudio.packages.${system}.default
      rocmPackages.rocminfo
      rocmPackages.rocm-smi
    ];
  };
}
