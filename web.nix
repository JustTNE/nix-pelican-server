{ config, inputs, pkgs, lib, ... }:
let
  #stable = inputs.nixpkgs-stable.legacyPackages."${pkgs.system}";
in {
  security.acme = {
    acceptTerms = true;
    defaults.email = "[EMAIL_HERE]";
  };
  services.nginx = {
    recommendedTlsSettings = true;
    # OPTIONAL VIRTUALHOSTS HERE
  };
  networking.firewall.allowedTCPPorts = [ 443 80 ];

  services.pingvin-share = {
    enable = true;
    nginx.enable = true;
    hostname = "[FIXME_SUBDOMAIN_HERE]";
    https = true;
    frontend = {
      port = 8080;
      #package = stable.pingvin-share.frontend;
    };
    backend = {
      port = 8081;
      #package = stable.pingvin-share.backend;
    };
    openFirewall = false;
  };

  systemd.services.pingvin-share-backend = lib.mkIf ((builtins.compareVersions (lib.getVersion pkgs.pingvin-share.backend) "1.11.1") != 1) {
    serviceConfig = {
      ExecStartPre = lib.mkForce [];
    };
  };

#  services.nginx.virtualHosts."${config.services.pingvin-share.hostname}".extraConfig = ''
#    location  = /autologin {
#      if ($cookie_access_token = "") {
#        return 307 "https://${config.services.pingvin-share.hostname}/api/oauth/auth/oidc";
#      }
#      return 307 "https://${config.services.pingvin-share.hostname}/";
#    }
#  '';
}
