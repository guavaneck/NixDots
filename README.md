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
