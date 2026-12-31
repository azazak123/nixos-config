{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.ddclient = {
    enable = true;
    username = "azazak123.dedyn.io";
    server = "update.dedyn.io";
    passwordFile = config.sops.secrets."ddclient/password".path;
    domains = [
      "azazak123.dedyn.io"
    ];
  };

  services.samba = {
    package = pkgs.samba4Full;
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "guest account" = "nobody";
        "map to guest" = "Bad User";
        "create mask" = "0664";
        "directory mask" = "0775";
        "force create mode" = "0664";
        "force directory mode" = "0775";
      };
      tmp = {
        path = "/mnt/mediatank/tmp";
        writable = "true";
        browseable = "yes";
        "guest ok" = "yes";
      };
      data = {
        path = "/mnt/datavault/vault";
        writable = "true";
        browseable = "yes";
        "guest ok" = "yes";
      };
      books = {
        path = "/mnt/mediatank/data/books";
        writable = "true";
        browseable = "yes";
        "guest ok" = "yes";
      };
      romm = {
        path = "/mnt/mediatank/data/romm/library";
        writable = "true";
        browseable = "yes";
        "guest ok" = "yes";
        # RomM service manages this tree as user romm; force guests to the
        # same user so service-created dirs stay writable over SMB.
        "force user" = "romm";
      };
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    settings.publish = {
      "disable-publishing" = false;
      "disable-user-service-publishing" = false;
      "publish-addresses" = true;
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
