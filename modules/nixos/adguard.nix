{ ... }:
let
  mkAdguardClient = name: ip: {
    inherit name;
    ids = [ ip ];
    use_global_settings = true;
  };
in
{
  services.adguardhome = {
    enable = true;
    mutableSettings = false;
    host = "127.0.0.1";
    port = 3000;

    settings = {
      user_rules = [
        "@@||home.agost.info^"  # Ignore Hagezi DNS Rebind Protection for my home domain
        "||home.agost.info^$dnstype=A|AAAA,dnsrewrite=100.98.245.53,client=100.64.0.0/10|fd7a:115c:a1e0::/48"
        "||home.agost.info^$dnstype=A|AAAA,dnsrewrite=192.168.1.166,client=~100.64.0.0/10|~fd7a:115c:a1e0::/48"
      ];

      clients = {
        persistent = [
          (mkAdguardClient "lift" "100.91.220.56")
          (mkAdguardClient "phone" "100.73.20.117")
          (mkAdguardClient "shallan" "100.82.30.0")
          (mkAdguardClient "urithiru" "100.98.245.53")
        ];
        runtime_sources = {
          hosts = true;
          rdns = true;
          arp = true;
          dhcp = true;
          whois = false;
        };
      };



      dns = {
        bind_hosts = [
          "0.0.0.0"
          "::"
        ];
        port = 53;

        # Encrypted upstream DNS
        upstream_dns = [
          "https://dns.quad9.net/dns-query"
        ];

        bootstrap_dns = [
          "9.9.9.9"
          "149.112.112.112"
          "2620:fe::fe"
          "2620:fe::9"
        ];

        # Privacy and security
        fallback_dns = [];
        enable_dnssec = true;
        edns_client_subnet.enabled = false;

        allowed_clients = [
          "127.0.0.0/8"
          "::1/128"
          "192.168.1.0/24"
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
        ];

        # Performance
        cache_enabled = true;
        cache_size = 67108864;
        cache_optimistic = true;

        # Local reverse DNS
        use_private_ptr_resolvers = true;
        local_ptr_upstreams = [
          "192.168.1.1"
        ];
      };


      filtering = {
        protection_enabled = true;
        filtering_enabled = true;
        parental_enabled = false;
        safe_search.enabled = false;

      };

      filters = [
          {
            enabled = true;
            url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
            name = "AdGuard DNS Filter";
            id = 1;
          }
          {
            enabled = true;
            url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
            name = "HaGeZi Multi PRO";
            id = 2;
          }
          {
            enabled = true;
            url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.medium.txt";
            name = "HaGeZi TIF Medium";
            id = 3;
          }
          {
            enabled = true;
            url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adguard/dns-rebind-protection.txt";
            name = "HaGeZi DNS Rebind Protection";
            id = 4;
          }
      ];
    };
  };

  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];
}
