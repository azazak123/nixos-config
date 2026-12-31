{ config, ... }:
{
  services.romm = {
    enable = true;
    # 8080 is taken by excalidraw on 127.0.0.1
    port = 8083;
    nginx.virtualHost = "romm.azazak123.dedyn.io";
    environmentFile = config.sops.templates."romm.env".path;
    extraEnvironment = {
      HASHEOUS_API_ENABLED = "true";
      SCAN_WORKER = "4";
    };
  };

  services.nginx.virtualHosts."romm.azazak123.dedyn.io" = {
    forceSSL = true;
    useACMEHost = "azazak123.dedyn.io";
  };

  fileSystems."/var/lib/romm/library" = {
    device = "/mnt/mediatank/data/romm/library";
    fsType = "none";
    options = [ "bind" ];
  };
}
