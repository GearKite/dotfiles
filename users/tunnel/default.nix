{
  users.users.tunnel = {
    isNormalUser = true;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDwkSEL1SqyaYwcr9zzkg0GHLw6a6s/61FlBYMHbzVfS"
    ];
  };

  services.openssh = {
    enable = true;

    extraConfig = ''
      Match User tunnel
        PubkeyAuthentication yes
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        AllowTcpForwarding local
        AllowAgentForwarding no
        X11Forwarding no
        PermitTunnel no
        AllowStreamLocalForwarding no
        PermitTTY no
        MaxSessions 0
      Match All
    '';
  };
}
