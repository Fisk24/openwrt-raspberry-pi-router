#!/bin/sh

# Configuration
ZIP_URL="http://www.mobile-stream.com/beta/openwrt/easytether-usb-tiny_0.8.9-5_openwrt-19.07.3.zip"
ZIP_FILE="easytether.zip"
IPK_PATH="19.07.3/brcm2708/bcm2710/easytether-usb-tiny_0.8.9-5_aarch64_cortex-a53.ipk"
EXTRACT_DIR="easytether_temp"

# 1. Update package list and install dependencies
echo "Updating package lists and installing dependencies..."
apk update
apk add unzip kmod-tun openssl-util wget

# 2. Download the driver zip
echo "Downloading EasyTether driver..."
wget -O "$ZIP_FILE" "$ZIP_URL"

# 3. Extract the specific IPK from the zip
echo "Extracting IPK for Raspberry Pi 5 (aarch64_cortex-a53)..."
unzip -j "$ZIP_FILE" "$IPK_PATH" -d .
# The -j flag junk paths, so the IPK is now in the current directory
IPK_FILE=$(basename "$IPK_PATH")

# 4. Extract the IPK contents
echo "Extracting IPK package..."
mkdir -p "$EXTRACT_DIR"
tar -C "$EXTRACT_DIR" -zxvf "$IPK_FILE"
cd "$EXTRACT_DIR"
tar -zxvf data.tar.gz

# 5. Manual Installation of files
echo "Installing files to system folders..."
mkdir -p /etc/easytether/empty
mkdir -p /etc/hotplug.d/usb

# Copy hotplug script and binary
cp etc/hotplug.d/usb/99-easytether-usb /etc/hotplug.d/usb/
cp usr/bin/easytether-usb /usr/bin/
chmod +x /usr/bin/easytether-usb

# 6. Generate ADB RSA Key
echo "Generating ADB key..."
openssl genpkey -algorithm rsa -pkeyopt rsa_keygen_bits:2048 -out /etc/easytether/adbkey

# 7. Network Configuration
echo "Configuring OpenWrt Network..."
uci set network.easytether=interface
uci set network.easytether.proto='dhcp'
uci set network.easytether.device='tap-easytether'
uci commit network
/etc/init.d/network restart

# 8. Firewall Configuration
echo "Configuring Firewall..."
uci add_list firewall.@zone[1].network='easytether'
uci commit firewall
/etc/init.d/firewall restart

# Cleanup
echo "Cleaning up temporary files..."
cd ../
rm -rf "$EXTRACT_DIR" "$ZIP_FILE" "$IPK_FILE"

echo "------------------------------------------------"
echo "Installation complete!"
echo "1. Connect your phone via USB."
echo "2. Enable EasyTether USB mode in the Android app."
echo "3. Ping google, or try to open a webpage."
echo "------------------------------------------------"

