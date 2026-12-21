include $(TOPDIR)/rules.mk

PKG_NAME:=edk2-ovmf
PKG_VERSION:=202411
PKG_RELEASE:=1

PKG_MAINTAINER:=erye998
PKG_LICENSE:=BSD-2-Clause-Patent

include $(INCLUDE_DIR)/package.mk

define Package/edk2-ovmf
  SECTION:=firmware
  CATEGORY:=Firmware
  TITLE:=EDK2 OVMF UEFI firmware
  URL:=https://github.com/tianocore/tianocore.github.io/wiki/OVMF
  DEPENDS:=
endef

define Package/edk2-ovmf/description
  EDK2 OVMF (Open Virtual Machine Firmware) provides UEFI firmware for virtual machines.
  This package includes the UEFI firmware binaries for QEMU/KVM virtual machines.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
endef

define Build/Compile
endef

define Package/edk2-ovmf/install
	$(INSTALL_DIR) $(1)/usr/share/OVMF
	$(INSTALL_BIN) $(CURDIR)/root/usr/share/OVMF/OVMF_CODE.fd $(1)/usr/share/OVMF/
	$(INSTALL_BIN) $(CURDIR)/root/usr/share/OVMF/OVMF_CODE.secboot.fd $(1)/usr/share/OVMF/
	$(INSTALL_BIN) $(CURDIR)/root/usr/share/OVMF/OVMF_VARS.fd $(1)/usr/share/OVMF/
	$(INSTALL_BIN) $(CURDIR)/root/usr/share/OVMF/OVMF_VARS.secboot.fd $(1)/usr/share/OVMF/
	$(INSTALL_BIN) $(CURDIR)/root/usr/share/OVMF/UefiShell.iso $(1)/usr/share/OVMF/
endef

$(eval $(call BuildPackage,edk2-ovmf))
