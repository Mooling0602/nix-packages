{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.programs.clash-nyanpasu;
  svc = cfg.service;
  user = if svc.user == null then null else config.users.users.${svc.user} or null;
  validUser = user != null && svc.user != "root" && user.isNormalUser && user.uid != 0;
  desktopDir =
    path: suffix: if path == null then "${user.home}/${suffix}/clash-nyanpasu" else toString path;
  configDir = desktopDir svc.configDir ".config";
  dataDir = desktopDir svc.dataDir ".local/share";
  desktopDirs = [
    configDir
    dataDir
  ];
in
{
  options.programs.clash-nyanpasu = {
    enable = lib.mkEnableOption "Clash Nyanpasu";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ../package.nix { }";
      description = "Clash Nyanpasu package providing both the desktop client and nyanpasu-service.";
    };

    service = {
      enable = lib.mkEnableOption "the privileged Clash Nyanpasu core service";

      user = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "alice";
        description = ''
          Normal desktop user to add to the nyanpasu group. Only grant this to
          a user trusted with root access: the service can run user-supplied cores.
        '';
      };

      configDir = lib.mkOption {
        type = lib.types.nullOr lib.types.externalPath;
        default = null;
        description = "Desktop configuration directory seen by the service. Defaults to ~/.config/clash-nyanpasu for the selected user.";
      };

      dataDir = lib.mkOption {
        type = lib.types.nullOr lib.types.externalPath;
        default = null;
        description = "Desktop data directory seen by the service. Defaults to ~/.local/share/clash-nyanpasu for the selected user.";
      };

      localIpcPolicy = lib.mkOption {
        type = lib.types.enum [
          "disable"
          "prefer"
          "force"
        ];
        default = "disable";
        description = "Use HTTP (disable), prefer a Unix socket with HTTP fallback (prefer), or require a Unix socket (force) for core control.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      environment.systemPackages = [ cfg.package ];
    })

    (lib.mkIf svc.enable {
      assertions = [
        {
          assertion = cfg.enable;
          message = "programs.clash-nyanpasu.service.enable requires programs.clash-nyanpasu.enable.";
        }
        {
          assertion = validUser;
          message = "programs.clash-nyanpasu.service.user must name a non-root normal user declared in users.users.";
        }
      ];
    })

    (lib.mkIf (cfg.enable && svc.enable && validUser) {
      # The helper looks up this group by name when authorizing local clients.
      users.groups.nyanpasu.members = [ svc.user ];

      systemd.services.elaina-nyanpasu-service = {
        description = "Clash Nyanpasu privileged core service";
        wantedBy = [ "multi-user.target" ];
        unitConfig.RequiresMountsFor = lib.concatMapStringsSep " " (
          dir: lib.replaceStrings [ "%" ] [ "%%" ] (builtins.toJSON dir)
        ) desktopDirs;

        path = [
          pkgs.util-linux
          pkgs.jq
        ];
        # Upstream's installer binds the canonical data directory to the desktop
        # UID and primary GID. Resolve both at startup, after user creation.
        preStart = ''
          set -euo pipefail
          user=${lib.escapeShellArg svc.user}
          uid=$(id -u -- "$user")
          gid=$(id -g -- "$user")
          test "$uid" -ne 0
          runuser -u "$user" -- mkdir -p -- ${lib.escapeShellArgs desktopDirs}
          data_dir=$(realpath -e -- ${lib.escapeShellArg dataDir})
          tmp=$(mktemp "$CONFIGURATION_DIRECTORY/.owner.XXXXXX")
          trap 'rm -f -- "$tmp"' EXIT
          jq -n --arg dir "$data_dir" --argjson uid "$uid" --argjson gid "$gid" \
            '{data_dir: $dir, owner: {uid: $uid, gid: $gid}}' > "$tmp"
          mv -fT -- "$tmp" "$CONFIGURATION_DIRECTORY/native-store-owner.json"
        '';

        serviceConfig = {
          User = "root";
          Group = "root";
          StateDirectory = "nyanpasu-service";
          ConfigurationDirectory = "nyanpasu-service";
          WorkingDirectory = "/var/lib/nyanpasu-service";
          ExecStart = utils.escapeSystemdExecArgs [
            "${cfg.package}/bin/nyanpasu-service"
            "server"
            "--nyanpasu-config-dir"
            configDir
            "--nyanpasu-data-dir"
            dataDir
            "--nyanpasu-app-dir"
            "${cfg.package}/bin"
            "--local-ipc-policy"
            svc.localIpcPolicy
            "--service"
          ];
          Restart = "on-failure";
        };
      };
    })
  ];
}
