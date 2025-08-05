{ pkgs, lib, config, ... }:
let
    cfg = config.garuda.services.pelican.wings;

    docker-directory = "/var/garuda/docker-compose-runner/pelican-wings";
	data-dir = "${docker-directory}/data/lib/";
	etc-dir = "${docker-directory}/data/etc";
    
    sslConfig = lib.types.submodule {
        options = {
            path = lib.mkOption {
                type = lib.types.path;
            };
            key = lib.mkOption {
                type = lib.types.str;
            };
            fullchain = lib.mkOption {
                type = lib.types.str;
            };
        };
    };

    wingsConfig = pkgs.writeText "wings-config.yml"
    ''
    debug: false
    uuid: ${cfg.uuid}
    token_id: ${cfg.token_id}
    token: ${cfg.token}
    api:
      host: 0.0.0.0
      port: ${builtins.toString cfg.port}
      ssl:
        enabled: ${if cfg.ssl != null then "true" else "false"}
        cert: ${if cfg.ssl != null then "/certs/${cfg.ssl.fullchain}" else "/dev/null"}
        key: ${if cfg.ssl != null then "/certs/${cfg.ssl.key}" else "/dev/null"}
    upload_limit: ${builtins.toString cfg.maxUpload}
    system:
      data: ${data-dir}/volumes
      root_directory: ${data-dir}
      log_directory: /var/log/pelican
      archive_directory: ${data-dir}/archives
      backup_directory: ${data-dir}/backups
      tmp_directory: /tmp/pelican
      sftp:
        bind_port: ${builtins.toString cfg.ftpPort}
      user:
        passwd_file: ${etc-dir}/passwd
    allowed_mounts: []
    remote: '${cfg.remote}'
    ${lib.optionalString (cfg.allowed_origin != null) ''
    allowed_origins:
    - ${cfg.allowed_origin}
    docker:
      network:
        interface: 10.2.0.1
        interfaces:
          v4:
            subnet: 10.2.0.0/24
            gateway: 10.2.0.1
      installer_limits:
        memory: 4096
    ''}
    '';
    # Envfile for configuration
    envfile = pkgs.writeText "envfile"
    ''
    certs="${if cfg.ssl != null then cfg.ssl.path else "/dev/null"}"
    data="${data-dir}"
    etc="${etc-dir}"
    '';
in {
    options.garuda.services.pelican.wings = {
        enable = lib.mkOption {
            type = lib.types.bool;
            description = "Enable Pelican Wings.";
            default = false;
        };
        ssl = lib.mkOption {
            type = lib.types.nullOr sslConfig;
            description = "Enable SSL with certificate info.";
            default = null;
        };
        port = lib.mkOption {
            type = lib.types.int;
            description = "Wings http port, has to be publically accessible.";
            default = 444;
        };
        ftpPort = lib.mkOption {
            type = lib.types.int;
            description = "Wings sftp port, has to be publically accessible.";
            default = 2022;
        };
        token_id = lib.mkOption {
            type = lib.types.str;
        };
        token = lib.mkOption {
            type = lib.types.str;
        };
        uuid = lib.mkOption {
            type = lib.types.str;
        };
        remote = lib.mkOption {
            type = lib.types.str;
            description = "Accessible address to pelican panel.";
        };
        allowed_origin = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
        };
        maxUpload = lib.mkOption {
            type = lib.types.int;
            default = 256;
        };
    };

    config = lib.mkIf cfg.enable {
        garuda.services.docker-compose-runner.pelican-wings = {
            source = ./wings;
            envfile = envfile;
            extraFiles = [{
              file = wingsConfig;
              targetFileName = "config.yaml";
              noClobber = true;
            }];
        };
        networking.firewall.allowedTCPPorts = [ cfg.port cfg.ftpPort ];
    };
}
