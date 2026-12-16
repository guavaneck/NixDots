{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
let
  version = "0.5.8";
  release =
    if stdenv.hostPlatform.isx86_64 then {
      suffix = "Linux-x64";
      hash = "sha256-weiGSnkAtUTaddbLZRto/p1hhBy5GQZhtQloWsvYwao=";
    } else if stdenv.hostPlatform.isAarch64 then {
      suffix = "Linux-ARM64";
      hash = "sha256-rVUzlbWBGAsps9Dc3XEOKP+BTXNbivtOW0vAMPqQdiM=";
    } else
      throw "altkeeper is only packaged for x86_64-linux and aarch64-linux";
in
stdenv.mkDerivation {
  pname = "altkeeper";
  inherit version;

  src = fetchurl {
    url = "https://github.com/BartolomeoRusso9/altkeeper/releases/download/v${version}/AltKeeper-v${version}-${release.suffix}.tar.gz";
    inherit (release) hash;
  };

  dontUnpack = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    install -d "$out/bin" "$out/share/licenses/altkeeper" "$out/share/doc/altkeeper"
    tar --extract --file "$src" --to-stdout "AltKeeper-v${version}-${release.suffix}/AltKeeper" > "$out/bin/altkeeper"
    tar --extract --file "$src" --to-stdout "AltKeeper-v${version}-${release.suffix}/LICENSE" > "$out/share/licenses/altkeeper/LICENSE"
    tar --extract --file "$src" --to-stdout "AltKeeper-v${version}-${release.suffix}/README.md" > "$out/share/doc/altkeeper/README.md"
    chmod 755 "$out/bin/altkeeper"

    runHook postInstall
  '';

  meta = {
    description = "Linux service and CLI for renewing and sideloading apps to iOS devices";
    homepage = "https://github.com/BartolomeoRusso9/altkeeper";
    license = lib.licenses.mit;
    mainProgram = "altkeeper";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
