{pkgs, inputs, ...}: let
  chatgptPkgs = import inputs.chatgpt-nixpkgs {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in {
  imports = [
    ./desktop.nix
    ./features/games/osu-stable.nix
  ];

  display = "1920x1080@60Hz";
  wayland.windowManager.sway.config.input."type:touchpad".dwt = "disabled";
  home = {
    username = "guava";

    packages = with pkgs; [
      aseprite
      google-chrome
      chatgptPkgs.chatgpt
      iloader
      qemu
      quickemu
    ];
  };
}
