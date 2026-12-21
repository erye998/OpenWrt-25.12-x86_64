OpenWrt PXE / TFTP boot directory
================================

This directory is the default `tftp_root` for dnsmasq-full.

TFTP and PXE are DISABLED by default:
  * `enable_tftp` is `0`, so dnsmasq does not listen on UDP/69.
  * `dhcp_boot` is not set, so DHCP does not advertise a boot file.

To enable PXE network boot:
  1. Format a partition (for example ext4) and mount it at a persistent path.
  2. Copy your own boot files (for example an iPXE/pxelinux.0 loader,
     configuration, kernel and initrd) there. Firmware images are not bundled.
  3. In LuCI open Network -> DHCP and DNS -> DHCP -> your LAN instance ->
     PXE/TFTP, then enable TFTP, set the TFTP root to the mounted directory
     and, if wanted, set the DHCP boot filename. Save and apply.
  4. Allow UDP/69 and the PXE boot ports from your LAN at the firewall.

If you keep the default overlay path `/srv/tftp`, disk space is limited by
the overlay partition. Large boot images should be kept on external storage.
