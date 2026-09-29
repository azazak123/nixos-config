{ pkgs, currentSystem, ... }:

{

  services.emacs = {
    enable = true;
    startWithUserSession = true;
  };

  stylix.targets.emacs.enable = false;

  programs.emacs = {
    enable = true;
    package =
      if currentSystem == "x86_64-linux" then
        pkgs.emacs-pgtk
      else
        (pkgs.emacs.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.fetchpatch {
              name = "fix-macos-tahoe-scrolling.patch";
              url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/2d6afb2ec4869b8dc3098541696d0d9d362cc8f0/patches/emacs-30/fix-macos-tahoe-scrolling.patch";
              hash = "sha256-hHo4NGxdkXyDuowo1jyFAG5R4sDgjCojQ7Psmj9A44A=";
            })
            (pkgs.fetchpatch {
              name = "fix-ns-x-colors.patch";
              url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/2d6afb2ec4869b8dc3098541696d0d9d362cc8f0/patches/emacs-30/fix-ns-x-colors.patch";
              hash = "sha256-nl0+JqjTiNOgALaX1YJ2lkXKk61Ze0ETdE3rpLiai54=";
            })
            (pkgs.fetchpatch {
              name = "fix-window-role.patch";
              url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/2d6afb2ec4869b8dc3098541696d0d9d362cc8f0/patches/emacs-28/fix-window-role.patch";
              hash = "sha256-H4Qj6n5uZsmsbdjjexGZctqhJk3gAXKiSnmnEO/LgTA=";
            })
            (pkgs.fetchpatch {
              name = "round-undecorated-frame.patch";
              url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/2d6afb2ec4869b8dc3098541696d0d9d362cc8f0/patches/emacs-30/round-undecorated-frame.patch";
              hash = "sha256-fjnmlM6dylDbcsCb5ELBJ40ZANacJALyiXQq6ujqTD4=";
            })
            (pkgs.fetchpatch {
              name = "system-appearance.patch";
              url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/2d6afb2ec4869b8dc3098541696d0d9d362cc8f0/patches/emacs-30/system-appearance.patch";
              hash = "sha256-nrPOgGQAJb/5brrrWJNDARY2jWNJ9OsMtO+LPVhHfbY=";
            })
          ];
        }));
    extraPackages = epkgs: [
      epkgs.treesit-grammars.with-all-grammars
      epkgs.jinx
    ];
  };

  xdg.configFile = {
    "emacs/init.el".source = ../dotfiles/emacs/init.el;
    "emacs/early-init.el".source = ../dotfiles/emacs/early-init.el;
    "emacs/modules".source = ../dotfiles/emacs/modules;
  };

  # programs.doom-emacs = {
  #   enable = true;
  #   doomDir = ../dotfiles/doom.d;
  # };
}
