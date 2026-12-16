{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.altkeeper;
in
{
  options.services.altkeeper = {
    enable = lib.mkEnableOption "AltKeeper, an iOS sideloading and app-refresh service";

    user = lib.mkOption {
      type = lib.types.str;
      description = "Unprivileged user that owns AltKeeper's pairing and account data.";
    };

    package = lib.mkPackageOption pkgs "altkeeper" { };

    stateDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/altkeeper";
      description = "Directory that stores pairing records, accounts, and renewal state.";
    };

    webBindAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Address for AltKeeper's web dashboard. Keep the default unless a trusted LAN needs access.";
    };

    webPort = lib.mkOption {
      type = lib.types.port;
      default = 8787;
      description = "TCP port for AltKeeper's web dashboard.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/altkeeper.env";
      description = ''
        Optional systemd environment file. A non-loopback dashboard requires it
        to define ALTKEEPER_WEB_PIN. Keep it out of the Nix store and this repository.
      '';
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Open the AltServer and mDNS ports needed for Wi-Fi refreshes on a trusted LAN.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.user != "";
        message = "services.altkeeper.user must name the user who will pair the iPhone.";
      }
      {
        assertion = cfg.webBindAddress == "127.0.0.1" || cfg.webBindAddress == "::1" || cfg.environmentFile != null;
        message = "A dashboard exposed beyond loopback needs services.altkeeper.environmentFile with ALTKEEPER_WEB_PIN.";
      }
    ];

    services.usbmuxd.enable = true;

    environment.systemPackages = [
      cfg.package
      pkgs.libimobiledevice
    ];

    systemd.tmpfiles.rules = [
      "d ${cfg.stateDir} 0700 ${cfg.user} users -"
    ];

    systemd.services.altkeeper = {
      description = "AltKeeper iOS sideloading and refresh service";
      documentation = [ "https://github.com/BartolomeoRusso9/altkeeper" ];
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" "usbmuxd.service" ];
      requires = [ "usbmuxd.service" ];

      serviceConfig = {
        User = cfg.user;
        WorkingDirectory = cfg.stateDir;
        EnvironmentFile = lib.optional (cfg.environmentFile != null) cfg.environmentFile;
        ExecStart = "${cfg.package}/bin/altkeeper serve --bind ${cfg.webBindAddress}:${toString cfg.webPort} --altserver";
        Restart = "on-failure";
        RestartSec = "5s";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        ReadWritePaths = [ cfg.stateDir ];
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ 49500 ];
      allowedUDPPorts = [ 5353 ];
    };
  };
}
