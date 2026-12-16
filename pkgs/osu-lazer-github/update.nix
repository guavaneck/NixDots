{
  writeShellApplication,
  curl,
  gnused,
  jq,
  nix,
  perl,
}:
writeShellApplication {
  name = "osu-lazer-update";
  runtimeInputs = [curl gnused jq nix perl];
  text = builtins.readFile ./update.sh;
}
