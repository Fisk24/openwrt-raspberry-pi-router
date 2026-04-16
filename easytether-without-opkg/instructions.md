# Installing EasyTether on OpenWrt running on a RaspberryPi 5
## First and foremost... WHY?!
The "Default" built in USB Tethering is oftentimes gated by your data plan.
Alot of cellular data providers will place harsh limits on the amount of data
you can use via the normal USB Tethering connection. 

Other tethering solutions either dont work on OpenWRT, Require a rooted phone, 
Or rely on proxies which can be difficult to setup on a router.  

It is conseivable that these instructions could work on other 
OpenWrt supported platforms but this is the only device ive tried this 
on so beware that it may or may not work in your specific use case!

Versions of OpenWrt newer then 25 do not use opkg and have switched to apk... GREAT!
Heres the problem: EasyTether has not released an APK package for their 
driver software. Only the opkg package exists. 

## So what do we do then?
Well we rip open the package and install it ourselves like a MAN.

Its actually relatively straight forward thought a little time consuming. 

Begin by downloading the OpenWrt driver from EasyTether's website.
- Specifically, you should download the OpenWrt 19.07.3+ -tiny version
- The tiny version is prefered because the openssl version of the package 
uses openssl1.1 and good luck getting that to work in most modern environments

Once you've downloaded the zip you will find that it is a sea of folders for various 
CPU architectures. 
You should use the version that most closely matches the architecture of your device
In my case using a Raspberry Pi 5 actually caused some confusion here. 
Running the following cat command on my Pi router:
`cat /etc/os-release` 
Reveals that my cpu architecture on the pi is "aarch64_cortex-a76"
`OPENWRT_ARCH="aarch64_cortex-a76"`

This was a tripping point because the offical labeling of the EasyTether drivers
only go as high as `aarch64_cortex-a53`. Note, the number after the last a is much 
smaller. 

None the less, i can report that this version of the binary DOES work. 
And it is the version this guide will be using. 

the location of the exact file in the mess of folders is here:
`/brcm2708/bcm2710/easytether-usb-tiny_0.8.9-5_aarch64_cortex-a53.ipk`
Again, i cannot stress this enough, if you arent using a raspberry pi 5 you 
will probably need to dig throught the folders to find the version of the driver 
that matches your architecture. 

Now down to brass tacks.

Copy the ipk driver package and transfer it to your routers file system 
in any way that works for you. 

I used SCP

`scp -O easytether-usb-tiny_0.8.9-5_aarch64_cortex-a53.ipk root@192.168.1.1:/root`

Then ssh into your router and begin the extraction process

`mkdir easytether`
`cd easytether`
`tar zxpvf ../easytether-usb-tiny_0.8.9-5_aarch64_cortex-a53.ipk`

You will find that the package extracted into a "data" and a "control" tarball
Extract the data archive
`tar zxpvf ./data.tar.gz`

Now you should see three new folders: etc, lib, usr

we need to copy some specific files from these into the correct system location.
One file in particular "empty" is actually extremely important and easytether will 
refuse to run without it even though it just an empty folder. so lets create it now.
`mkdir -p /etc/easytether/empty`

we should also create the hotplug.d usb folder if it doesnt already exist...
`mkdir -p /etc/hotplug.d/usb`
and copy the hotplug script into it
`cp etc/hotplug.d/usb/99-easytether-usb /etc/hotplug.d/usb`

and last but not least, the easytether-usb binary executable
`cp usr/bin/easytether-usb /usr/bin`

## IMPORTANT
We have to install some dependencies for EasyTether to work.
`apk add kmod-tun openssl-util`

And finally, since we installed the -tiny version of EasyTether we need to manually 
create the adb rsa key that EasyTether will use to authenticate with your phone.
`openssl genpkey -algorithm rsa -pkeyopt rsa_keygen_bits:2048 -out /etc/easytether/adbkey`

## At this point in time EasyTether should technically be working!
connect you phone to your router via usb. open the EasyTether pro app and make sure 
usb mode is turned on.

then in your ssh shell to your router run:
`easytether-usb -d`

If all went according to plan you should now see EasyTether establish a connection 
to your phone. TADA!

## But we arent quite done yet....
We need to configure openwrt to use the connection as part of our WAN.

so again in your ssh shell run:

`uci set network.easytether=interface`
`uci set network.easytether.proto='dhcp'`
`uci set network.easytether.device='tap-easytether'`
`uci commit network`
`/etc/init.d/network restart`

this will configure the interface. 
and then we need to add it to our WAN firewall zone. 

uci add_list firewall.@zone[1].network='easytether'
uci commit firewall
/etc/init.d/firewall restart

And after that whole saga of file coppies and commands the only thing left to do
is browse the web! So connect to your routers LAN and try watching a youtube video.

For bonus points, turn off your phones wifi and make sure mobile data is the only 
path to the internet. That way you can be 100% sure that your web content is being
served through your phone.
