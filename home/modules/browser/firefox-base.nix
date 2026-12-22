{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  bookmarks = import ./bookmarks.nix;
in

{
  nativeMessagingHosts =
    with pkgs;
    [
      tridactyl-native
    ]
    ++ lib.optionals config.programs.keepassxc.enable [ keepassxc ];
  profiles = {
    default = {
      settings = {
        "signon.rememberSignons" = false;
        "findbar.highlightAll" = true;
        "extensions.autoDisableScopes" = 0;
      };
      extensions = {
        force = true;
        packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
          firefox-color
          libredirect
          keepassxc-browser
          react-devtools
          sponsorblock
          tridactyl
          ublock-origin
        ];
      };
      bookmarks = {
        force = true;
        settings = [
          {
            toolbar = true;
            bookmarks = [
              bookmarks.nixos
            ];
          }
        ];
      };
    };
  };
  policies = {
    DefaultDownloadDirectory = "\${home}/dl";
    "3rdparty".Extensions."keepassxc-browser@keepassxc.org".settings = {
      defaultGroup = "browser";
      defaultPasskeyGroup = "browser";
    };
    "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite.filterLists = [
      "user-filters"
      "ublock-filters"
      "ublock-badware"
      "ublock-privacy"
      "ublock-unbreak"
      "ublock-quick-fixes"
      "easylist"
      "adguard-spyware-url"
      "easyprivacy"
      "urlhaus-1"
      "curben-phishing"
      "plowe-0"
      "https://raw.githubusercontent.com/DandelionSprout/adfilt/master/LegitimateURLShortener.txt"
      "fanboy-cookiemonster"
    ];
    ExtensionSettings = {
      "7esoorv3@alefvanoon.anonaddy.me" = {
        default_area = "navbar";
      };
      "keepassxc-browser@keepassxc.org" = {
        default_area = "navbar";
        private_browsing = true;
      };
      "@react-devtools" = {
        default_area = "navbar";
        private_browsing = true;
      };
      "sponsorBlocker@ajay.app" = {
        default_area = "navbar";
        private_browsing = true;
      };
      "tridactyl.vim@cmcaine.co.uk".settings = {
        private_browsing = true;
      };
      "uBlock0@raymondhill.net".settings = {
        default_area = "navbar";
        private_browsing = true;
      };
    };
  };
}
