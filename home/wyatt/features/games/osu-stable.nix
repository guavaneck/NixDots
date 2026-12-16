{pkgs, inputs, ...}: let
  osuStable = inputs.osu-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    postPatch =
      (old.postPatch or "")
      + ''
        substituteInPlace install-nix.sh \
          --replace-fail "--auto-close --no-cancel" "--auto-close"
      '';
  });
in {
  home.packages = [osuStable];
}
