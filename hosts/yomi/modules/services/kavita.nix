{ config, lib, pkgs, ... }:
{
  services.kavita = {
    enable = true;
    settings.TokenKey = config.sops.secrets."kavita/token".path;
  };
}
