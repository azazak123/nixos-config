{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.firefly-iii = {
    enable = true;
    enableNginx = true;
    virtualHost = "firefly.local";
    settings = {
      APP_KEY_FILE = config.sops.secrets."firefly-iii/app-key".path;
      APP_URL = "http://192.168.50.106:8082";
      SITE_OWNER = "azazaka2002@gmail.com";
      DB_CONNECTION = "sqlite";
      TZ = "Europe/Kyiv";
    };
  };
}
