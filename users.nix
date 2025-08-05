{ inputs, ... }: {
  users.users = {
    [FIXME_USER_HERE] = {
      isNormalUser = true;
      description = "[FIXME_USER_HERE]";
      extraGroups = [ "networkmanager" "wheel" "docker" ];
      openssh.authorizedKeys.keyFiles = [ inputs.keys_[FIXME_USER_HERE] ];
    };
    [FIXME_USER_HERE] = {
      isNormalUser = true;
      description = "[FIXME_USER_HERE]";
      extraGroups = [ "networkmanager" "wheel" "docker" ];
    };
    [FIXME_USER_HERE] = {
      isNormalUser = true;
      description = "[FIXME_USER_HERE]";
      extraGroups = [ "networkmanager" "wheel" "docker" ];
    };
#    andi = {
#      isNormalUser = true;
#      description = "andi";
#    };
  };

  # Sudo configuration
  security.sudo.extraRules = [
    {
      users = [ "[FIXME_USER_HERE]" "[FIXME_USER_HERE]" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
