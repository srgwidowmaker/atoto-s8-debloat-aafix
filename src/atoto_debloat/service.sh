#!/system/bin/sh
# ATOTO S8 debloat v2 - disable telemetry + unused preinstalled apps on boot.
# pm disable-user is reversible (pm enable). Cameras are intentionally NOT here.
(
  until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
  sleep 8
  LOG=/data/local/tmp/atoto_debloat.log
  echo "$(date) debloat v2 run" > "$LOG" 2>/dev/null
  PKGS="
# --- telemetry / updaters / background services ---
org.atoto.gps
com.abupdate.fota_demo_iot
android.rockchip.update.service
com.atoto.speechtotext
com.aidl.atoto.store
com.atoto.carsysteminfo
com.atoto.keepaliveservice
com.envo.monoauth
# --- optional: unused-on-MY-unit apps. Delete any line you still use ---
net.easyconn
com.ex.dabplayer.pad
com.syt.tmps
net.esimx.lpaui
org.prowl.torque
com.atoto.light
com.spotify.music
com.pandora.android
"
  for p in $(echo "$PKGS" | grep -v "^#"); do
    if pm list packages | grep -q "package:$p$"; then
      pm disable-user --user 0 "$p" >/dev/null 2>&1 \
        && echo "$(date) disabled $p" >> "$LOG" 2>/dev/null \
        || echo "$(date) FAILED  $p" >> "$LOG" 2>/dev/null
    else
      echo "$(date) absent   $p" >> "$LOG" 2>/dev/null
    fi
  done
) &
