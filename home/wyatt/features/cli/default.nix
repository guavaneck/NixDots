{pkgs, ...}: {
  imports = [
    ./fish.nix
    ./git.nix
  ];

  home.packages = with pkgs; [
    ripgrep
    dosfstools
    gparted
    bluetui
    fd
    bat
    eza
    nh
    zip
    p7zip
    appimage-run
    freshfetch
    codex
    nodejs
    python3
    omp
  ];
}
