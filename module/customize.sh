# Install-time check (v0.3.1, 2026-11-12). Sourced by KernelSU / Magisk after unpacking.
# Static overlays are only registered when their SDK version matches the ROM. Without them
# Android never hands IMS over to PhhIms, so refuse other Android versions instead of
# installing something that cannot work.
# ROM with its own IMS (v0.3.12): a new install is refused. An update of an installed module goes
# through, so an older version that would still mount PhhIms is replaced by one that stays inactive.
. "$MODPATH/rom-ims.sh"
if own=$(rom_ims); then
  ui_print "! This ROM has its own VoLTE and Wi-Fi calling:"
  ui_print "  $own"
  ui_print "  The module is not needed there and would get in its way."
  ui_print "  Turn on VoLTE (and Wi-Fi calling) in the SIM settings instead."
  if [ -d /data/adb/modules/phhims_volte ]; then
    ui_print "- Updating anyway: this version stays inactive on this ROM."
    ui_print "  Remove the module after the reboot."
  else
    abort "! Not installed: the ROM brings its own IMS."
  fi
fi
# PhhIms already there on a new install (v0.3.13): the ROM ships it, or another VoLTE module is
# active. Two copies of the same package would fight over the IMS role.
if [ ! -d /data/adb/modules/phhims_volte ]; then
  phh=$(pm path me.phh.ims 2>/dev/null | head -n 1)
  if [ -n "$phh" ]; then
    ui_print "! PhhIms is already installed: ${phh#package:}"
    ui_print "  Either the ROM ships it or another VoLTE module is active."
    ui_print "  Use that one, or remove the other module first."
    abort "! Not installed: PhhIms is already there."
  fi
fi
sdk=$(getprop ro.build.version.sdk)
release=$(getprop ro.build.version.release)
case "$sdk" in
  37)
    ui_print "- Android $release (SDK $sdk): tested"
    rm -rf "$MODPATH/overlays-sdk36"
    ;;
  36)
    ui_print "- Android $release (SDK $sdk): using the SDK 36 overlays"
    ui_print "  Android 16 is a test, untested so far. Please report"
    ui_print "  the status button result in the XDA thread or on GitHub."
    rm -rf "$MODPATH/ovl/product/overlay"
    mv "$MODPATH/overlays-sdk36" "$MODPATH/ovl/product/overlay"
    ;;
  *)
    abort "! Needs Android 17 (SDK 37) or Android 16 (SDK 36). This ROM: Android $release (SDK $sdk)."
    ;;
esac
case "$(getprop ro.product.device)" in
  r8q*) ;;
  *) ui_print "! Made for the Galaxy S20 FE Snapdragon (r8q). This device: $(getprop ro.product.device)" ;;
esac
