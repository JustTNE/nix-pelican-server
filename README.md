## nix-pelican-server

This is a very thrown together, probably not very well coded full nixos configuration for running a pelican panel + wings all in one server with nix flakes, authentik as SSO (you can set this up in pelican for all your user accounts too), pingvin share based file sharing as well with netdata for monitoring if needed, automatic SSL, fully docker based where nixos official services don't exist.

The docs for this are going to be non-existent since it is not "intended" to be used as-is without modification. In general: Search the entire project for strings containing "[fixme" and correct all the values. System updates are applied via the `garuda-update` command. Docker containers are not updated automatically. Run docker compose pull and then restart the docker compose runner service for the container in question to apply updates to it. One important thing is that you disable wings installation until you have the correct values (token, etc), otherwise you will have to delete its docker-compose-runner folder at `/var/garuda/docker-compose-runner/pelican-wings`.

`/etc/secrets/pelican/env` contains:
OAUTH_AUTHENTIK_ENABLED=true
OAUTH_AUTHENTIK_CLIENT_ID=[fixme]
OAUTH_AUTHENTIK_CLIENT_SECRET=[fixme]
OAUTH_AUTHENTIK_BASE_URL=https://[fixme_domain]

`/etc/secrets/authentik.env` contains
PG_PASS=[fixme]
AUTHENTIK_SECRET_KEY=[fixme]
AUTHENTIK_WEB__WORKERS=1
AUTHENTIK_WEB__THREADS=1
AUTHENTIK_WORKER__CONCURRENCY=1

Licensed under AGPLv3. If you do not follow the terms of this license, you may not use this software.