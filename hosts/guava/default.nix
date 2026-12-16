{inputs, ...}: {
  imports = [
    ./hardware-configuration.nix

    ../common/global
    ../common/users/wyatt

    ../common/optional/sway.nix
    ../common/optional/docker.nix
    ../common/optional/pipewire.nix
    ../common/optional/steam.nix
    ../common/optional/obs.nix

    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  home-manager.users.guava = import ../../home/wyatt/guava.nix;

  services.flatpak = {
    enable = true;
    packages = [{appId = "com.parsecgaming.parsec"; origin = "flathub";}];
    update.auto.enable = true;
  };
  services.usbmuxd.enable = true;

  xdg.portal.wlr.settings.screencast = {
    chooser_type = "none";
    output_name = "eDP-1";
  };

  networking.hostName = "guava";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.bluetooth.enable = true;

  system.stateVersion = "24.05";
}
