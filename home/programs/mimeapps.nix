{ pkgs, lib, ... }:

lib.mkIf pkgs.stdenv.isLinux {
  home.packages = with pkgs; [ qview ];

  home.sessionVariables.BROWSER = "floorp";

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      let
        browser = [ "floorp.desktop" ];
        images = [ "qview.desktop" ];
        media = [ "mpv.desktop" ];
        pdf = [ "org.kde.okular.desktop" ];
        office = [ "onlyoffice-desktopeditors.desktop" ];
      in
      {
        "text/html" = browser;
        "x-scheme-handler/http" = browser;
        "x-scheme-handler/https" = browser;
        "x-scheme-handler/about" = browser;
        "x-scheme-handler/unknown" = browser;

        "image/bmp" = images;
        "image/gif" = images;
        "image/jpeg" = images;
        "image/png" = images;
        "image/svg+xml" = images;
        "image/tiff" = images;
        "image/webp" = images;

        "audio/flac" = media;
        "audio/mp4" = media;
        "audio/mpeg" = media;
        "audio/ogg" = media;
        "audio/wav" = media;
        "audio/x-wav" = media;
        "video/mp4" = media;
        "video/quicktime" = media;
        "video/webm" = media;
        "video/x-matroska" = media;
        "video/x-msvideo" = media;

        "application/pdf" = pdf;

        "application/msword" = office;
        "application/vnd.ms-excel" = office;
        "application/vnd.ms-powerpoint" = office;
        "application/vnd.oasis.opendocument.presentation" = office;
        "application/vnd.oasis.opendocument.spreadsheet" = office;
        "application/vnd.oasis.opendocument.text" = office;
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" = office;
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = office;
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = office;
        "text/csv" = office;
      };
  };
}
