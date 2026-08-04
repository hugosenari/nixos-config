{lib, ...}:
{
  services.nscd.enable   = false;                  # no local dns
  system.nssModules      = lib.mkForce [];         # no nss modules please
  networking.enableIPv6  = false;                  # no IPv6
  networking.search      = ["localhost" "ka.gy"];  # we are ka.gy
  networking.nameservers = [
    "192.174.68.104"     # ns.inwx.com the ka.gy domain admin
    "1.1.1.1"            # cloudflare dns
    "8.8.8.8"            # google dns
    "9.9.9.9"            # quad9 dns
  ];
  networking.firewall.enable       = false;
  networking.networkmanager.enable = true;
  # client SSH config
  programs.ssh.extraConfig         = ''
    Host *
      AddKeysToAgent yes
      HashKnownHosts yes
      SendEnv LANG LC_*
    Host *.ka.gy
      IdentityAgent none
      PKCS11Provider /run/current-system/sw/lib/libtpm2_pkcs11.so
  '';

1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
2: wlo1: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether 7c:70:db:b4:6e:73 brd ff:ff:ff:ff:ff:ff
    altname wlp0s20f3
    altname wlx7c70dbb46e73
    inet 192.168.1.19/24 brd 192.168.1.255 scope global dynamic noprefixroute wlo1
       valid_lft 43358sec preferred_lft 43358sec
    inet6 2804:3bb4:19f:f800:1dc2:89c1:1bf3:1439/64 scope global dynamic noprefixroute 
       valid_lft 172930sec preferred_lft 86530sec
    inet6 fe80::4a28:acb2:86f:bbf4/64 scope link noprefixroute 
       valid_lft forever preferred_lft forever

  # server SSH config
  services.openssh.enable      = true;      # login over network
  services.openssh.listenAddresses = [
    {addr = "0.0.0.0"; port = 22; }
    {addr = "[fe80::4a28:acb2:86f:bbf4]";    port = 22; }
    {addr = "[2804:3bb4:19f:f800:1dc2:89c1:1bf3:1439]";    port = 22; }
  ];
  # TPM2 Authorities that I trust (all ka.gy machines)
  services.openssh.extraConfig = "\nTrustedUserCAKeys ${./ssh.ka.gy.pub}\n"; 
  security.tpm2.enable         = true;
  security.tpm2.abrmd.enable   = true;
  security.tpm2.pkcs11.enable  = true;
  security.tpm2.tctiEnvironment.enable    = true;
  security.tpm2.tctiEnvironment.interface = "tabrmd";
}
