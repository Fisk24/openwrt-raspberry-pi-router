# This program is designed to restore my openwrt router to a baseline 
# working state that includes the following features
#
# - usb-C serial console access
# - wireguard client + interface and firewall configuration (no peer config or secrets included)
# - wireless lan configured in AP mode (with test password, change after restore)
# - wireless lan configuration for client mode (useful for downloading initial packages)
# - easytether for smartphone usb tethering (main source of internet access)
#
# Step 1: install packages.
# Step 2: restore config files
# Step 3: install easytether
