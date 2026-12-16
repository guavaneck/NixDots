package_file="${1:-$PWD/pkgs/osu-lazer-github/default.nix}"
if [[ ! -f "$package_file" ]]; then
  echo "Package expression not found: $package_file" >&2
  exit 2
fi

latest_url="$(curl --fail --silent --show-error --location \
  --output /dev/null --write-out '%{url_effective}' \
  https://github.com/ppy/osu/releases/latest)"
latest_tag="${latest_url##*/}"
latest_version="${latest_tag%-lazer}"
current_version="$(sed -n 's/^[[:space:]]*version = "\([^"]*\)";/\1/p' "$package_file")"

if [[ ! "$latest_version" =~ ^[0-9]+(\.[0-9]+)+$ || "$latest_tag" != *-lazer ]]; then
  echo "Could not determine the latest osu! release." >&2
  exit 1
fi

if [[ "$current_version" == "$latest_version" ]]; then
  echo "osu! is already up to date ($current_version)."
  exit 0
fi

asset_url="https://github.com/ppy/osu/releases/download/$latest_tag/osu.AppImage"
new_hash="$(nix store prefetch-file "$asset_url" --json | jq -er '.hash | select(startswith("sha256-"))')"

OSU_VERSION="$latest_version" OSU_HASH="$new_hash" perl -0pi -e '
  s/version = "[^"]+";/version = "$ENV{OSU_VERSION}";/;
  s/hash = "sha256-[^"]+";/hash = "$ENV{OSU_HASH}";/;
' "$package_file"

echo "Updated osu! from $current_version to $latest_version."
