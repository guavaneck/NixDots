# NixDots

NixOS and Home Manager configurations for two SwayFX machines. Both machines retain the existing `guava` and `rokakaka` login accounts. Only the primary account on each host gets a managed desktop and its applications.

![NixDots desktop showing SwayFX, Waybar, Kitty, Yazi, and Nixvim](docs/screenshot.png)

| Host | Managed account | Host-specific features |
| --- | --- | --- |
| `guava` | `guava` | Intel laptop, systemd-boot, internal display, Parsec, iLoader, QEMU, osu!stable |
| `rokakaka` | `rokakaka` | AMD desktop, GRUB dual boot, ROCm, Gamescope, Mumble server, osu!lazer and Deadlock |

## Layout

```text
flake.nix                    Pinned inputs and host entry points
hosts/<host>/                Hardware, boot, system services, account-to-profile wiring
hosts/common/                Shared system modules and login accounts
home/wyatt/<host>.nix        Packages and preferences for the primary account on a host
home/wyatt/desktop.nix       Shared SwayFX, Waybar, Fish, Nixvim and application settings
home/wyatt/features/        Home Manager feature modules
modules/home-manager/        Reusable Home Manager options
pkgs/, overlays/, wallpapers/ Local packages, overlays and wallpapers
```

`wyatt` is a configuration namespace, not a login. To add another managed user, declare its NixOS account and explicitly assign a Home Manager profile in the host's module. Register a new host in `flake.nix` only after supplying its own hardware configuration. Install personal applications in the relevant `home.packages`; put boot dependencies, hardware integration and machine services in `hosts/`.

## Build and activate

```bash
git clone https://github.com/guavaneck/NixDots.git ~/NixDots
cd ~/NixDots
sudo nixos-rebuild build --flake .#guava     # Or .#rokakaka; builds without switching
sudo nixos-rebuild switch --flake .#guava    # Only on the matching machine
```

Do not switch to either configuration on unrelated hardware. Leave `system.stateVersion` and `home.stateVersion` at `24.05` when updating inputs. If flakes are not yet enabled, add `--extra-experimental-features 'nix-command flakes'` to Nix commands.

The Fish `upgrade` alias rebuilds from `~/NixDots` for the running hostname. It does not change pins. Update them explicitly from the checkout:

```bash
nix flake update              # Flake inputs
nix run .#osu-lazer-update    # Desktop osu!lazer AppImage
nix run .#iloader-update      # Laptop iLoader AppImage
```

Review the resulting Git diff before rebuilding.

## Laptop iPhone and iPad tools

`guava` installs [iLoader](https://iloader.app/) for its primary account and enables the `usbmuxd` system service. Open iLoader from the launcher or run `iloader`, connect and unlock the device, accept the trust prompt, and follow the [SideStore setup instructions](https://docs.sidestore.io/). SideStore handles refreshes on-device through its LocalDevVPN connection; iLoader does not run a background refresh server.

Rebuild the host, then open iLoader from the application launcher or run `iloader`:

```bash
sudo nixos-rebuild switch --flake .#guava
iloader
```

Connect and unlock the phone, accept the **Trust This Computer** prompt, sign in to iLoader with the Apple Account used for SideStore, and choose **Install SideStore (Stable)**. Do not remove the existing SideStore app first.

On the phone, trust the resulting Developer App in **Settings → General → VPN & Device Management**, enable Developer Mode if required, and connect LocalDevVPN. Open SideStore, sign in with that same Apple Account, then use **My Apps → the days counter next to SideStore** to finish its first refresh. Keep LocalDevVPN connected whenever SideStore installs, updates, or refreshes an app.

SideStore updates itself over the air. Apple can nevertheless change its private signing/authentication protocols without notice, so update SideStore and iLoader promptly when either reports an update. The iLoader package is pinned and checksum verified; update it with:

```bash
nix run .#iloader-update
git diff -- pkgs/iloader/default.nix
sudo nixos-rebuild switch --flake .#guava
```

The updater only changes the pinned package expression; review the diff before rebuilding.

AltKeeper is separate and disabled by default. To opt in, import `hosts/common/optional/altkeeper.nix` in the chosen host and set `services.altkeeper.enable = true;` and `services.altkeeper.user` to the local account that handles pairing. Keep pairing records and environment files out of Git. The dashboard binds to loopback and firewall ports stay closed by default; enable `services.altkeeper.openFirewall` only for Wi-Fi refreshes on a trusted network. Update the package with `nix run .#altkeeper-update`.

## Local WPointer checkout on `guava`

WPointer is a separate local project, not a dependency of the GitHub flake. To keep using it, put this `flake.nix` in a directory **outside** `~/NixDots`, adjusting paths if needed:

```nix
{
  inputs.nixdots.url = "path:/home/guava/NixDots";
  inputs.wpointer.url = "path:/home/guava/Projects/WPointer";

  outputs = {nixdots, wpointer, ...}: {
    nixosConfigurations.guava = nixdots.nixosConfigurations.guava.extendModules {
      modules = [
        wpointer.nixosModules.default
        {programs.wpointer.enable = true;}
      ];
    };
  };
}
```

Run `sudo nixos-rebuild switch --flake path:/path/to/local-wrapper#guava` to activate the extended configuration. Use this command instead of the plain `upgrade` alias when you want WPointer. After changing either local input, run `nix flake update --flake path:/path/to/local-wrapper` before rebuilding.

## Create a user or host

### Add a user to an existing host

If I were adding the account `alex` to the existing `guava` host, I would first copy the complete Home Manager tree so Alex could customize it independently:

```bash
cp -r home/wyatt home/alex
```

I would keep or remove features in `home/alex/guava.nix` and change its username:

```nix
{ pkgs, ... }: {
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

  home.username = "alex";
}
```

The filename stays `guava.nix` because it describes Alex's profile on the `guava` host. This is also where I would set Alex's packages, wallpaper, display, and other host-specific Home Manager options.

Home Manager does not create the account itself, so I would create `hosts/common/users/alex/default.nix`:

```nix
{ config, pkgs, ... }: {
  users.users.alex = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" "video" "audio" "docker" "networkmanager" ];
  };

  home-manager.users.alex =
    import ../../../../home/alex/${config.networking.hostName}.nix;
}
```

Then I would add that module to `hosts/guava/default.nix` alongside the existing user module:

```nix
imports = [
  ./hardware-configuration.nix
  ../common/global
  ../common/users/wyatt
  ../common/users/alex
  # ...
];
```

That is all the wiring required for another user on an existing machine. I would not change `flake.nix`, because `guava` is already registered there.

### Add a new host

For a new machine named `mango`, I would:

1. Create `hosts/mango/default.nix` and its `hardware-configuration.nix`, usually by copying the closest existing host and then replacing all hardware- and boot-specific settings.
2. Set `networking.hostName = "mango";` in that host configuration.
3. Import the appropriate module from `hosts/common/users/`.
4. Add `home/<person>/mango.nix` with the desired imports and `home.username` for the account that will use the machine.
5. Register the host in `flake.nix`:

   ```nix
   nixosConfigurations.mango = nixpkgs.lib.nixosSystem {
     modules = [ ./hosts/mango ];
     specialArgs = { inherit inputs outputs; };
   };
   ```

The important path is:

```text
flake.nix
  -> hosts/mango/default.nix
     -> hosts/common/users/<person>/default.nix
        -> home/<person>/mango.nix
```

I would then build the registered host with:

```bash
sudo nixos-rebuild switch --flake .#mango
```

## Customization

### Installing packages

Packages used only by one account should normally go in that host's Home Manager profile. Add them to `home.packages` in `home/<user>/<hostname>.nix`:

```nix
{ pkgs, ... }: {
  home.packages = with pkgs; [
    blender
    obsidian
    prismlauncher
  ];
}
```

Packages needed by every user on a machine, during system startup, or by system services belong in the host configuration instead. Add them to `environment.systemPackages` in `hosts/<hostname>/default.nix`:

```nix
{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    brightnessctl
    qemu
  ];
}
```

Put packages shared by several of your Home Manager profiles in one of the imported feature modules rather than repeating them in every host file. For example, CLI tools shared by Wyatt's profiles live in `home/wyatt/features/cli/default.nix`.

After adding a package, rebuild the host:

```bash
sudo nixos-rebuild switch --flake .#<hostname>
```

### Setting a wallpaper

Copy the image into `wallpapers/`, then expose it in `wallpapers/default.nix`:

```nix
{ ... }: {
  black = ./black-wallpaper.jpg;
  mountains = ./mountains.jpg;
}
```

Select it in `home/<user>/<hostname>.nix`:

```nix
{ pkgs, ... }: {
  wallpaper = pkgs.wallpapers.mountains;
}
```

The profile must import `./features/wallpaper.nix`. That module starts `swaybg` as a user service and displays the selected image using fill mode. A path can also be assigned directly, but adding it to `pkgs.wallpapers` keeps the wallpaper collection named and reusable across hosts.

### Changing fonts

Font defaults are defined in `home/<user>/features/desktop/common/font.nix`. Set both the font family name expected by applications and the Nix package that provides it:

```nix
{ pkgs, ... }: {
  fontProfiles = {
    enable = true;

    monospace = {
      name = "JetBrainsMono Nerd Font";
      package = pkgs.nerd-fonts.jetbrains-mono;
      size = 12;
    };

    regular = {
      name = "Inter";
      package = pkgs.inter;
      size = 12;
    };
  };
}
```

The font-profile module installs both packages and enables fontconfig. The monospace profile is consumed by Kitty and Waybar, while the regular profile is available to desktop applications. Use the font's exact family name; the package attribute and displayed family name are often different.

### Local packages and overlays

`pkgs/` contains packages maintained by this repository. Each package gets its own directory and is exported from `pkgs/default.nix`:

```nix
{ pkgs ? import <nixpkgs> {}, ... }: {
  koan = pkgs.callPackage ./koan {};
  my-tool = pkgs.callPackage ./my-tool {};
}
```

`overlays/default.nix` extends the normal Nixpkgs package set. Its `additions` overlay makes everything exported from `pkgs/default.nix` available as `pkgs.<name>` and also exposes the wallpaper collection as `pkgs.wallpapers`. The `modifications` overlay is the place to override or alter existing Nixpkgs packages.

Because the overlays are applied globally in `hosts/common/global/default.nix`, a local package can be installed like any other package:

```nix
home.packages = [ pkgs.koan ];
```

The `flake-inputs` overlay also exposes packages supplied by flake inputs through `pkgs.inputs.<input-name>`. Most users only need to edit `pkgs/` when packaging software that is not already available from Nixpkgs or another flake input.
