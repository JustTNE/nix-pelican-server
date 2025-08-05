{
    description = "Gameserver flake";

    inputs = {
        # Nixpkgs+GNS configuration
        garuda.url = "gitlab:garuda-linux/garuda-nix-subsystem/stable";
        # Only for packages broken in unstable
        # nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-24.11";

        # SSH keys
        keys_[FIXME_USER_HERE].url = "https://github.com/[FIXME_USER_HERE].keys";
        keys_[FIXME_USER_HERE].flake = false;

        authentik_compose = {
          url = "https://goauthentik.io/docker-compose.yml";
          flake = false;
        };
    };

    outputs = { self, garuda, ... } @ inputs:
    let
        system = "x86_64-linux";
        specialArgs = {
            inherit inputs;
        };
    in
    {
        nixosConfigurations.[FIXME_HOSTNAME_HERE] = garuda.lib.garudaSystem {
            inherit system specialArgs;
            modules = [ ./configuration.nix ];
        };
    };
}
