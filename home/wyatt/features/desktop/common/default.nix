{pkgs, ...}: {
  imports = [
    ./discord.nix
    ./firefox.nix
    ./font.nix
    ./wayland
    ./theme.nix
    ./phone-mic.nix
    ./godot.nix
  ];

  home.packages = [
    pkgs.krita
  ];

  # Keep AT-SPI available to desktop applications and accessibility clients.
  home.sessionVariables.GTK_A11Y = "atspi";

  systemd.user.services.at-spi-dbus-bus = {
    Unit = {
      Description = "Accessibility services bus";
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.a11y.Bus";
      ExecStart = "${pkgs.at-spi2-core}/libexec/at-spi-bus-launcher";
      Slice = "session.slice";
      TimeoutStopSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
