{ pkgs, inputs, ... }: 
let
  compose = pkgs.stdenvNoCC.mkDerivation {
  	name = "authentik-compose";
  	src = inputs.authentik_compose;
  	dontUnpack = true;
  	dontBuild = true;
  	installPhase = ''
          mkdir $out
  	  substitute $src $out/docker-compose.yml --replace-fail "- database:/var/lib/postgresql/data" "- ./database:/var/lib/postgresql/data" --replace-fail "- redis:/data" "- ./redis:/data" --replace-fail "command: server" $'command: server\n    extra_hosts:\n      - host.docker.internal:host-gateway' --replace-fail "---" $'---\n\nnetworks:\n  default:\n    driver_opts:\n      com.docker.network.bridge.name: br-authentik'
  	'';
  };
in
{
  garuda.services.docker-compose-runner.authentik = {
    source = compose;
    envfile = "/etc/secrets/authentik.env";
    extraEnv = {
    	COMPOSE_PORT_HTTP = "127.0.0.1:9000";
    	COMPOSE_PORT_HTTPS = "127.0.0.1:9443";
    };
  };

  networking.firewall.trustedInterfaces = [ "br-authentik" ];

  services.nginx.virtualHosts = {
	  "[FIXME_DOMAIN_HERE]" = {
	      enableACME = true;
              serverAliases = [ "[FIXME_SUBDOMAIN_FOR_NETDATA_HERE]" ];
	      forceSSL = true;
	      locations."/".proxyPass = "http://127.0.0.1:9000/";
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
	      proxy_set_header        "Connection" "";
	      '';
	  };
  };
}
