{ ... }: {
    imports = [
        ./docker-compose-runner.nix
        ./pelican/panel.nix
        ./pelican/wings.nix
    ];
}
