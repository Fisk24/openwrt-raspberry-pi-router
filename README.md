# OpenWRT Raspberry Pi Router Instructions and Configs
This repository tracks the various changes and configurations 
I've used to create a WiFi travel router using a raspberry pi 5 and OpenWrt.

While not intended to be a guide, I have tried to document what I have done 
in the clearest language possible.

## So far the project includes write-ups on the following:
- Boilerplate Template configuration for connecting to WiFi in client mode
    > for bootstrapping Openwrt using WiFi instead of Ethernet. 
- A basic setup for terminal access via a USB serial console connection 
    > vital for troubleshooting if the device cannot be accessed via the network.
- A WireGuard client, as well as a script that can generate necessary configuration
    values by parsing a normal WireGuard peer configuration file.
- Manual installation instructions for easy-tether.
    > Used as a mobile internet connection without a 5G hat and a separate SIM card.

