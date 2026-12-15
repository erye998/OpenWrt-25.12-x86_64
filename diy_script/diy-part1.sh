#!/bin/bash
#
# OpenWrt 25.12 lean build - part 1 (runs before `scripts/feeds update -a`)
# Only the feeds and packages needed by the requested LuCI applications are added.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${GITHUB_WORKSPACE:-$(cd "$SCRIPT_DIR/.." && pwd)}"

echo "========== DIY part 1: feeds and vendored packages =========="

# Known x86 intel-microcode parallel-build fix (the official recipe may race
# while creating the ipkg staging directory).
MF="package/firmware/intel-microcode/Makefile"
if [ -f "$MF" ]; then
  awk '
    /mkdir.*intel-ucode-ipkg/ && !done {
      print "\trm -rf $(PKG_BUILD_DIR)/intel-ucode-ipkg"
      print "\tmkdir -p $(PKG_BUILD_DIR)/intel-ucode-ipkg"
      done=1
      next
    }
    { print }
  ' "$MF" > "$MF.tmp" && mv "$MF.tmp" "$MF"
fi

# Use the actively maintained LuCI 25.12 tree for the requested LuCI apps and
# the official LinkEase iStore feed for luci-app-store/taskd.
sed -i -E '/^src-git[[:space:]]+(luci|passwall_packages|istore)[[:space:]]/d' feeds.conf.default
cat >> feeds.conf.default <<'EOF'
src-git luci https://github.com/coolsnowwolf/luci.git;openwrt-25.12
src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main
src-git istore https://github.com/linkease/istore;main
EOF

# Small, build-independent apps/front-ends vendored in this repository:
#   * luci-app-accesscontrol        (Lean LuCI master, build include adjusted)
#   * ddns-go                       (kenzok8/openwrt-packages)
#   * quickstart + LuCI page        (kenzok8/openwrt-packages)
#   * wrtbwmon + luci-app-wrtbwmon  (xuanranran/openwrt-package)
if [ -d "$REPO_ROOT/custom-packages" ]; then
  cp -a "$REPO_ROOT/custom-packages/." package/
fi

echo "Feeds configured:"
grep '^src-git' feeds.conf.default
echo "Vendored packages:"
find package -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort
echo "========== DIY part 1 complete =========="
