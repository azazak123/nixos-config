{ pkgs, lib, config, currentSystem, ... }:

let
  isDarwin = currentSystem == "aarch64-darwin";
  emacsPkg = config.services.emacs.package;
in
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

  # Run the daemon from the Cocoa bundle binary, not bin/emacs: without the
  # .app bundle context NSApp never initialises as a GUI app, so
  # `emacsclient -c` cannot create frames.
  launchd.agents.emacs.config.ProgramArguments = lib.mkIf isDarwin (lib.mkForce [
    "${config.services.emacs.package}/Applications/Emacs.app/Contents/MacOS/Emacs"
    "--fg-daemon"
  ]);

  # Spotlight entry: nix CLI tools are invisible to Spotlight (it only
  # indexes .app bundles), and upstream `services.emacs.client` only emits
  # a Linux .desktop file. A shell-script bundle is enough for launching;
  # (AppleScript would additionally be needed for Finder "Open With".)
  home.file = lib.mkIf isDarwin {
    "Applications/EmacsClient.app/Contents/Info.plist".text = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleExecutable</key><string>EmacsClient</string>
        <key>CFBundleIdentifier</key><string>org.nix-community.home.emacsclient</string>
        <key>CFBundleName</key><string>EmacsClient</string>
        <key>CFBundlePackageType</key><string>APPL</string>
        <key>CFBundleShortVersionString</key><string>1.0</string>
        <key>CFBundleIconFile</key><string>EmacsClient</string>
      </dict>
      </plist>
    '';
    "Applications/EmacsClient.app/Contents/MacOS/EmacsClient" = {
      executable = true;
      text = ''
        #!/bin/sh
        # tip: change following line as you need
        exec ${emacsPkg}/bin/emacsclient --alternate-editor= --create-frame "$@" &>/dev/null 2>&1 &
      '';
    };
    "Applications/EmacsClient.app/Contents/Resources/EmacsClient.icns".source =
      "${config.services.emacs.package}/Applications/Emacs.app/Contents/Resources/Emacs.icns";
  };

  # programs.doom-emacs = {
  #   enable = true;
  #   doomDir = ../dotfiles/doom.d;
  # };
}
