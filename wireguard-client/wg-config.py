#! /usr/bin/env python
import sys, configparser

def address_parser(address):
    #Address = 10.2.0.2/32, 2a07:b944::2:2/128
    address_list_raw = address.split(",")
    for i, addr in enumerate(address_list_raw):
        address_list_raw[i] = addr.strip()

    return address_list_raw

def main():
    config_path = sys.argv[1]
    wireguard_config = configparser.ConfigParser()
    wireguard_config.read(config_path)

    # Configuration parameters
    WG_IF   = "wg0"
    WG_SERV = wireguard_config["Peer"]["Endpoint"].split(":")[0]
    WG_PORT = wireguard_config["Peer"]["Endpoint"].split(":")[1]
    if "PresharedKey" in wireguard_config["Peer"].keys():
        WG_PSK = wireguard_config["Peer"]["PresharedKey"]
    else:
        WG_PSK = None
    WG_PUB  = wireguard_config["Peer"]["PublicKey"]
    WG_KEY  = wireguard_config["Interface"]["PrivateKey"]
    WG_ADDR = address_parser(wireguard_config["Interface"]["Address"])

    print(f"""# Configure firewall
uci rename firewall.@zone[0]="lan"
uci rename firewall.@zone[1]="wan"
uci del_list firewall.wan.network="{WG_IF}"
uci add_list firewall.wan.network="{WG_IF}"
uci commit firewall
service firewall restart
""")
    print(f"""# Configure network
uci -q delete network.{WG_IF}
uci set network.{WG_IF}="interface"
uci set network.{WG_IF}.proto="wireguard"
uci set network.{WG_IF}.private_key=\"{WG_KEY}\"""")
    for addr in WG_ADDR:
        print(f"uci add_list network.{WG_IF}.addresses=\"{addr}\"")

    print(f"""\n# Add VPN peers
uci -q delete network.wgserver
uci set network.wgserver="wireguard_{WG_IF}"
uci set network.wgserver.public_key="{WG_PUB}" """)

    if WG_PSK != None:
        print(f"uci set network.wgserver.preshared_key=\"{WG_PSK}\"")
    
    print(f"""uci set network.wgserver.endpoint_host="{WG_SERV}"
uci set network.wgserver.endpoint_port="{WG_PORT}"
uci set network.wgserver.persistent_keepalive="25"
uci set network.wgserver.route_allowed_ips="1"
uci add_list network.wgserver.allowed_ips="0.0.0.0/0"
uci add_list network.wgserver.allowed_ips="::/0"
uci commit network
service network restart
""")

if __name__ == "__main__":
    main()
