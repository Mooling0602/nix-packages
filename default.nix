{
  pkgs ? import <nixpkgs> { config.allowUnfree = true; },
}:

{
  bakaxl = pkgs.callPackage ./pkgs/by-name/ba/bakaxl/package.nix { };
  qoder = pkgs.callPackage ./pkgs/by-name/qo/qoder/package.nix { };
  qoder-ide = pkgs.callPackage ./pkgs/by-name/qo/qoder-ide/package.nix { };
  clawd-on-desk = pkgs.callPackage ./pkgs/by-name/cl/clawd-on-desk/package.nix { };
  clash-nyanpasu = pkgs.callPackage ./pkgs/by-name/cl/clash-nyanpasu/package.nix { };
  clash-nyanpasu-nightly = pkgs.callPackage ./pkgs/by-name/cl/clash-nyanpasu-nightly/package.nix { };
  pebble-mail = pkgs.callPackage ./pkgs/by-name/pe/pebble-mail/package.nix { };
  openfic = pkgs.callPackage ./pkgs/by-name/op/openfic/package.nix { };
  elyterminal = pkgs.callPackage ./pkgs/by-name/el/elyterminal/package.nix { };
  niri-input-portal = pkgs.callPackage ./pkgs/by-name/ni/niri-input-portal/package.nix { };
  startlive = pkgs.callPackage ./pkgs/by-name/st/startlive/package.nix { };
  xiaomi-mimo-desktop = pkgs.callPackage ./pkgs/by-name/xi/xiaomi-mimo-desktop/package.nix { };
}
