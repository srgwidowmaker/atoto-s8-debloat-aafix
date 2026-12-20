#!/system/bin/sh
# Re-enable everything this module disabled. Run as root (adb shell su, or a root shell).
for p in \
  org.atoto.gps com.abupdate.fota_demo_iot android.rockchip.update.service \
  com.atoto.speechtotext com.aidl.atoto.store com.atoto.carsysteminfo \
  com.atoto.keepaliveservice com.envo.monoauth net.easyconn com.ex.dabplayer.pad \
  com.syt.tmps net.esimx.lpaui org.prowl.torque com.atoto.light \
  com.spotify.music com.pandora.android ; do
  pm enable "$p" >/dev/null 2>&1 && echo "enabled $p"
done
