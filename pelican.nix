{ ... }: {
    garuda.services.pelican.panel = {
        enable = true;
        fqdn = "[FIXME_SUBDOMAIN_HERE]";
        wings = {
            uuid = "[FIXME_WINGS_UUID_FROM_PANEL_WEB_UI_HERE]";
            token_id = "[FIXME_WINGS_TOKEN_ID_FROM_PANEL_WEB_UI_HERE]";
            token = "[FIXME_WINGS_TOKEN_FROM_PANEL_WEB_UI_HERE]";
        };
        envFile = "/etc/secrets/pelican/env";
    };
}
