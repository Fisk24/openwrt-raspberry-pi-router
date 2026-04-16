#! /usr/bin/env bash
# This program will create a full backup of configuration files and installed packages

mkdir -p /tmp/clean_backup/boot
mkdir -p /tmp/cleam_backup/etc/config
mkdir -p /tmp/clean_backup/etc/modules.d
mkdir -p /tmp/clean_backup/etc/hotplug.d/usb

# OPENWRT Core configs
cp /etc/config/dhcp     /tmp/clean_backup/etc/config
cp /etc/config/dropbear /tmp/clean_backup/etc/config
cp /etc/config/firewall /tmp/clean_backup/etc/config
cp /etc/config/fstab    /tmp/clean_backup/etc/config
cp /etc/config/network  /tmp/clean_backup/etc/config
cp /etc/config/wireless /tmp/clean_backup/etc/config

# Adguardhome configs
cp -r /etc/adguardhome /tmp/clean_backup/etc 
cp /etc/config/adguardhome /tmp/clean_backup/etc/config

# Samba config
cp /etc/config/samba4 /tmp/clean_backup/etc/config

# Hotplug wireguard script
cp /etc/hotplug.d/usb/99a-reset-wg-after-tether /tmp/clean_backup/etc/hotplug.d/usb

# USB Serial Console
cp /etc/modules.d/90-config-over-usb /tmp/clean_backup/etc/modules.d
cp /etc/inittab /tmp/clean_backup/etc 
cp /boot/config.txt /tmp/clean_backup/boot

# Generate list of installed packages
apk info -q > /tmp/clean_backup/packages.txt

# Redact secrets
sed -i -E "s/option (key|password|private_key|public_key|endpoint_host|endpoint_port) .*/option \1 'REDACTED'/g" /tmp/clean_backup/config/* 

# Create archive
tar -czf /tmp/openwrt_github_backup.tar.gz -C /tmp/clean_backup . 

# Clean up after ourselves
rm -rf /tmp/clean_backup
