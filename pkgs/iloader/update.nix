{
  writeShellApplication,
  curl,
  jq,
  nix,
  perl,
}:
writeShellApplication {
  name = "iloader-update";
  runtimeInputs = [
    curl
    jq
    nix
    perl
  ];
  text = ''
    set -euo pipefail

    package_file="''${1:-$PWD/pkgs/iloader/default.nix}"
    if [[ ! -f "$package_file" ]]; then
      echo "Package expression not found: $package_file" >&2
      echo "Run this from the repository root or pass pkgs/iloader/default.nix explicitly." >&2
      exit 2
    fi

    release="$(curl --fail --silent --show-error --location \
      https://api.github.com/repos/nab138/iloader/releases/latest)"
    version="$(jq --exit-status --raw-output '.tag_name | sub("^v"; "")' <<< "$release")"
    if [[ ! "$version" =~ ^[0-9][0-9A-Za-z._-]*$ ]]; then
      echo "Unexpected release tag: $version" >&2
      exit 1
    fi

    asset_hash() {
      local asset_name="$1"
      local hash
      hash="$(jq --exit-status --raw-output --arg name "$asset_name" \
        '.assets[] | select(.name == $name) | .digest | sub("^sha256:"; "")' <<< "$release")"
      if [[ ! "$hash" =~ ^[a-f0-9]{64}$ ]]; then
        echo "Invalid SHA-256 for $asset_name" >&2
        exit 1
      fi
      nix hash convert --hash-algo sha256 --from base16 --to sri "$hash"
    }

    x86_hash="$(asset_hash "iloader-linux-amd64.AppImage")"
    arm_hash="$(asset_hash "iloader-linux-aarch64.AppImage")"

    VERSION="$version" X86_HASH="$x86_hash" ARM_HASH="$arm_hash" \
      perl -0pi -e '
        s/version = "[^"]+";/version = "$ENV{VERSION}";/;
        s/(suffix = "amd64";\s+hash = ")[^"]+/$1$ENV{X86_HASH}/;
        s/(suffix = "aarch64";\s+hash = ")[^"]+/$1$ENV{ARM_HASH}/;
      ' "$package_file"

    echo "Updated $package_file to iLoader v$version."
    echo "Review the diff, then run: sudo nixos-rebuild switch --flake .#guava"
  '';
}
