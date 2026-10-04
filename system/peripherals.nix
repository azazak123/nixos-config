{ pkgs, ... }:

{
  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    extraConfig.pipewire."99-sunshine" = {
    "context.modules" = [
      {
        name = "libpipewire-module-loopback";
        args = {
          "node.description" = "Sunshine_Audio";
          "capture.props" = {
            "node.name" = "Sunshine_Sink";
            "media.class" = "Audio/Sink";
            "audio.position" = [ "FL" "FR" ];
          };
          "playback.props" = {
            "node.name" = "Sunshine_Loopback";
            "audio.position" = [ "FL" "FR" ];
            # "target.object" is intentionally omitted — audio routes to the default output automatically
          };
        };
      }
    ];
  };
  };
  security.rtkit.enable = true;

  # Network discovery
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Printing and scanning
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.sane-airscan ];
  };
  services.ipp-usb.enable = true;
  services.printing.enable = true;
}
