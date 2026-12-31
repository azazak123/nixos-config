{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Some services depend on sops, so we need it here
  sops = {
    defaultSopsFile = ../../../secrets/yomi.yaml;
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    secrets = {
      "ddclient/password" = { };
      "kavita/token" = {
        owner = "kavita";
      };
      "firefly-iii/app-key" = {
        owner = "firefly-iii";
        mode = "0400";
      };
      "romm/igdb-client-id" = { };
      "romm/igdb-client-secret" = { };
      "romm/retroachievements-username" = { };
      "romm/retroachievements-api-key" = { };
      "romm/steamgriddb-api-key" = { };
    };
    templates = {
      "romm.env" = {
        owner = "romm";
        content = ''
          IGDB_CLIENT_ID=${config.sops.placeholder."romm/igdb-client-id"}
          IGDB_CLIENT_SECRET=${config.sops.placeholder."romm/igdb-client-secret"}
          RETROACHIEVEMENTS_USERNAME=${config.sops.placeholder."romm/retroachievements-username"}
          RETROACHIEVEMENTS_API_KEY=${config.sops.placeholder."romm/retroachievements-api-key"}
          STEAMGRIDDB_API_KEY=${config.sops.placeholder."romm/steamgriddb-api-key"}
        '';
      };
    };
  };

  systemd.services.jellyfin.environment.LIBVA_DRIVER_NAME = "iHD";
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libva-vdpau-driver
      intel-compute-runtime-legacy1
      vpl-gpu-rt
    ];
  };

  systemd.services.transmission.serviceConfig = {
    Restart = "always";
    RestartSec = 30;
  };

  systemd.tmpfiles.rules = [
    "d /mnt/datavault/photo/immich 0755 immich immich -"
    "d /mnt/datavault/vault 0777 nobody nogroup -"
    "d /mnt/mediatank/tmp 0777 nobody nogroup -"
    "d /mnt/mediatank/data/downloads/transmission 0775 transmission multimedia - -"
    "d /mnt/mediatank/data/media/arr/shows 0775 sonarr multimedia - -"
    "d /mnt/mediatank/data/media/arr/movies 0775 radarr multimedia - -"
    "d /mnt/mediatank/data/books 0777 nobody nogroup -"
    "d /mnt/mediatank/data/romm 0755 root root -"
    "d /mnt/mediatank/data/romm/library 0777 root root -"
    "d /home/azazak123/containers/wishlist/uploads 0775 root - - -"
    "d /home/azazak123/containers/wishlist/data 0775 root - - -"
    "d /var/lib/moonraker 0775 moonraker moonraker - -"
  ];

  programs = {
    fish.enable = true;
    git.enable = true;
    direnv.enable = true;
  };
}
