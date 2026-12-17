{
  ...
}: {
  services.flatpak = {
    enable = true;
    packages = [
      {
        appId = "com.parsecgaming.parsec";
        origin = "flathub";
      }
    ];
    update.auto.enable = true;
  };
}
