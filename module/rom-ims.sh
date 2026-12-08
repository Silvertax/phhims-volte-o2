# ROM with its own IMS (v0.3.12). Sourced by customize.sh, post-fs-data.sh, service.sh and action.sh.
# Official LineageOS builds for the S20 FE ship their own IMS stack since the changes of 2026-11-28
# (hardware/lineage/generic-ims: ImsStack, package com.android.imsstack, plus Iwlan for Wi-Fi
# calling). PhhIms from this module and the ROM's IMS then get in each other's way, so the module
# stays inactive on such a ROM.
ROM_IMS_PKG=com.android.imsstack

# Prints where the ROM's own IMS app is and returns 0 if there is one. "early" skips the package
# manager, which is not running yet in post-fs-data.
rom_ims() {
  for d in /system_ext/priv-app /system/system_ext/priv-app /system/priv-app /product/priv-app \
           /system/product/priv-app; do
    if [ -d "$d/ImsStack" ]; then
      echo "$d/ImsStack"
      return 0
    fi
  done
  [ "$1" = early ] && return 1
  p=$(pm path "$ROM_IMS_PKG" 2>/dev/null | head -n 1)
  if [ -n "$p" ]; then
    echo "${p#package:}"
    return 0
  fi
  return 1
}
