{ pkgs, lib, config, ... }:
let
    cfg = config.garuda.services.pelican.panel;

    wingsCfg = lib.types.submodule {
        options = {
            token_id = lib.mkOption {
                type = lib.types.str;
            };
            token = lib.mkOption {
                type = lib.types.str;
            };
            uuid = lib.mkOption {
                type = lib.types.str;
            };
        };
    };

    caddyfile = pkgs.writeText "pelican-caddyfile"
    ''
    {
        admin off
        servers {
            trusted_proxies static 10.1.0.1
        }
    }

    :80 {
        root * /var/www/html/public
        encode gzip

    	php_fastcgi 127.0.0.1:9000 {
      	    env PHP_VALUE "upload_max_filesize = ${builtins.toString cfg.maxUpload}M
                           post_max_size = ${builtins.toString cfg.maxUpload}M"
    	}
        file_server
    }
    '';
in {
    options.garuda.services.pelican.panel = {
        enable = lib.mkOption {
            type = lib.types.bool;
            description = "Enable Pelican Panel together with an NGINX reverse proxy.";
            default = false;
        };
        wings = lib.mkOption {
            type = lib.types.nullOr wingsCfg;
            description = "Enable Wings and configure Wings to connect to pelican.";
            default = null;
        };
        nginx = lib.mkOption {
            type = lib.types.bool;
            description = "Configure nginx reverse proxy";
            default = true;
        };
        internalPort = lib.mkOption {
            type = lib.types.int;
            description = "Panel internal port before reverse proxy.";
            default = 81;
        };
        fqdn = lib.mkOption {
            type = lib.types.str;
        };
        envFile = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = null;
        };
        maxUpload = lib.mkOption {
            type = lib.types.int;
            default = 256;
        };
    };

    config = lib.mkIf cfg.enable {
        garuda.services.docker-compose-runner.pelican-panel = {
            source = ./panel;
            envfile = cfg.envFile;
            extraFiles = [{
              file = caddyfile;
              targetFileName = "Caddyfile";
            }];
            extraEnv = {
            	port = builtins.toString cfg.internalPort;
            	fqdn = cfg.fqdn;
            };
        };
        # Allow the pelican dashboard container to access the local host
        networking.firewall.trustedInterfaces = [ "br-pelican" ];

        services.nginx = lib.mkIf cfg.nginx {
            enable = true;
            virtualHosts = {
	            "${cfg.fqdn}" = {
	                enableACME = true;
	                forceSSL = true;
	                locations."/".proxyPass = "http://127.0.0.1:${builtins.toString cfg.internalPort}/";
		        locations."/livewire" = {
		            proxyPass = "http://127.0.0.1:${builtins.toString cfg.internalPort}/livewire";
		            extraConfig = "client_max_body_size ${builtins.toString cfg.maxUpload}M;";
		        };
	                extraConfig = ''
	                proxy_redirect          off;
	                proxy_connect_timeout   60s;
	                proxy_send_timeout      60s;
	                proxy_read_timeout      60s;
	                proxy_http_version      1.1;
	                proxy_buffering         off;
	                proxy_request_buffering off;
	                proxy_set_header        Upgrade $http_upgrade;
	                proxy_set_header        Connection $connection_upgrade;
	                proxy_set_header        Host $host;
	                proxy_set_header        X-Real-IP $remote_addr;
	                proxy_set_header        X-Forwarded-For $remote_addr;
	                proxy_set_header        X-Forwarded-Proto $scheme;
	                proxy_set_header        X-Forwarded-Port 443;
	                proxy_set_header        X-Forwarded-Host $host;
	                proxy_set_header        X-Forwarded-Server $host;
	                proxy_set_header        Proto $scheme;
	                '';
	            };
            };
        };

        garuda.services.pelican.wings = lib.mkIf (cfg.wings != null) {
            enable = true;
            ssl = {
                path = "/var/lib/acme/${cfg.fqdn}/";
                fullchain = "fullchain.pem";
                key = "key.pem";
            };
            token_id = cfg.wings.token_id;
            token = cfg.wings.token;
            uuid = cfg.wings.uuid;
            remote = "http://localhost:${builtins.toString cfg.internalPort}";
            allowed_origin = "https://${cfg.fqdn}";
            maxUpload = cfg.maxUpload;
        };
    };
}
