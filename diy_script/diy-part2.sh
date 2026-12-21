#!/bin/bash
#
# OpenWrt 25.12 lean build - part 2 (runs after config copy, before defconfig)
# Minimal, readable board/app tweaks only. No GXNAS branding or extra plugins.
#
set -euo pipefail

echo "========== DIY part 2: board and default settings =========="

# Keep only the requested applications from the LuCI feed. Besides making the
# image lean, this avoids Kconfig recursive-dependency errors from unrelated,
# unselected Lean apps (for example homeproxy/sing-box-tiny, ipsec-vpnd/
# strongswan and the two samba apps). firewall and package-manager are the
# standard system pages, not third-party plugins.
KEEP_LUCI_APPS=" quickstart netdata diskman store wrtbwmon passwall ddns-go dockerman ttyd udpxy upnp accesscontrol wol qemu firewall package-manager "
for appdir in package/feeds/luci/luci-app-*; do
  [ -e "$appdir" ] || [ -L "$appdir" ] || continue
  app="${appdir##*/luci-app-}"
  case "$KEEP_LUCI_APPS" in
    *" $app "*) ;;
    *)
      echo "Removing unrequested LuCI application: $app"
      rm -rf -- "$appdir"
      ;;
  esac
done

# `scripts/feeds install -a` builds its package index while symlinks are still
# being created, so custom LuCI packages can be recorded with unresolved
# dependencies. Drop that stale metadata and rebuild it from the final,
# pruned package tree during `make defconfig`.
rm -rf tmp

# Default LAN address: http://192.168.10.1
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# Larger conntrack table for a router running containers / proxy tools.
SYSCTL_FILE="package/base-files/files/etc/sysctl.conf"
if [ -f "$SYSCTL_FILE" ]; then
  grep -q '^net.netfilter.nf_conntrack_max=' "$SYSCTL_FILE" || \
    echo 'net.netfilter.nf_conntrack_max=65535' >> "$SYSCTL_FILE"
fi

# ttyd terminal auto-login as root (same convenience setting as before).
if [ -f feeds/packages/utils/ttyd/files/ttyd.config ]; then
  sed -i 's#/bin/login#/bin/login -f root#' feeds/packages/utils/ttyd/files/ttyd.config
fi

# Make Argon the default theme: stop the bootstrap theme defaults script from
# overwriting luci.main.mediaurlbase (Argon's own uci-defaults selects it).
find feeds/luci/themes -type f -path '*/uci-defaults/*' -exec \
  sed -i '/set luci.main.mediaurlbase=\/luci-static\/bootstrap/d' {} + 2>/dev/null || true

echo "========== DIY part 2 complete =========="
