include $(TOPDIR)/rules.mk

LUCI_TITLE:=QEMU Virtual Machine Manager
LUCI_PKGARCH:=all
LUCI_DEPENDS:=+luci-compat +qemu-x86_64-softmmu +qemu-img +qemu-bridge-helper +qemu-firmware-seabios +qemu-firmware-pxe +edk2-ovmf +kmod-kvm-intel +kmod-kvm-amd +kmod-tun +kmod-vhost-net +socat
LUCI_MAINTAINER:=erye998
PKG_LICENSE:=MIT

PKG_VERSION:=1.1
PKG_RELEASE:=1

include $(TOPDIR)/feeds/luci/luci.mk

define Package/luci-app-qemu/install
	$(INSTALL_DIR) $(1)/usr/lib/qemu
	$(INSTALL_BIN) ./root/usr/lib/qemu/actions $(1)/usr/lib/qemu/
	chmod +x $(1)/usr/lib/qemu/actions
endef

# call BuildPackage
