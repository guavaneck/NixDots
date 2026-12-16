{pkgs, ...}: let
  account = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = ["wheel" "video" "audio" "docker" "networkmanager"];
  };
in {
  users.mutableUsers = true;
  users.users.guava = account;
  users.users.rokakaka = account // {
    extraGroups = account.extraGroups ++ ["render"];
  };
}
