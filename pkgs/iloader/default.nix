{
  appimageTools,
  fetchurl,
  lib,
  stdenv,
}:
let
  version = "2.4.3";
  release =
    if stdenv.hostPlatform.isx86_64 then {
      suffix = "amd64";
      hash = "sha256-favmLekJXomXZ9KkMxiHwX5pFHV2RN6Glshj1/UnRZw=";
    } else if stdenv.hostPlatform.isAarch64 then {
      suffix = "aarch64";
      hash = "sha256-Xmb2VggTk67CZ9Zv+zkjTYH4170lqyB5/nOPDbzkkBs=";
  } else
    throw "iloader is only packaged for x86_64-linux and aarch64-linux";
  src = fetchurl {
    url = "https://github.com/nab138/iloader/releases/download/v${version}/iloader-linux-${release.suffix}.AppImage";
    inherit (release) hash;
  };
  appimageContents = appimageTools.extract {
    pname = "iloader";
    inherit version src;

    # iLoader's current AppImage bundles display-stack libraries which are
    # incompatible with current Mesa on NixOS/Wayland. Let EGL use the host's
    # ABI-compatible copies instead.
    postExtract = ''
      rm -f "$out"/usr/lib/libwayland-*.so.* \
        "$out"/usr/lib/libxkbcommon.so.* \
        "$out"/usr/lib/libxcb-*.so.*
    '';
  };
in
appimageTools.wrapAppImage {
  pname = "iloader";
  inherit version;
  src = appimageContents;

  meta = {
    description = "Desktop installer for SideStore and iOS IPA files";
    homepage = "https://github.com/nab138/iloader";
    license = lib.licenses.mit;
    mainProgram = "iloader";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
