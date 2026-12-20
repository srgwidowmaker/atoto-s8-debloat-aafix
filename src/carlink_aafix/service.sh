#!/system/bin/sh
# Car Link AA watchdog (v6): v5 logic, settle trimmed to 1s, plus a timing line
# "CONNECTED after Ns" measured from phone-on-hotspot to live AA stream. That
# number tells us whether the ~30s is our reaction latency or the AA handshake.
(
  until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
  sleep 10
  PKG=com.syu.carlink
  LOG=/data/local/tmp/carlink_aafix.log
  STUCK_SECS=5
  COOLDOWN=60
  SETTLE=1
  THRESH_KB=10
  echo "$(date) v6 watchdog started" > "$LOG" 2>/dev/null

  wifi_bytes() {
    awk '/(wlan|p2p|ap[0-9]|softap)/ {
           line=$0; sub(/^ */,"",line); split(line,a,":");
           n=split(a[2],b," "); sum += b[1] + b[9]
         } END{print sum+0}' /proc/net/dev 2>/dev/null
  }
  throughput_kbps() {
    b1=$(wifi_bytes); sleep 1; b2=$(wifi_bytes)
    d=$(( (b2 - b1) / 1024 )); [ "$d" -lt 0 ] && d=0; echo "$d"
  }
  peers_0x2() { awk 'NR>1 && $3=="0x2"{print $1}' /proc/net/arp 2>/dev/null; }
  sock_to_peer() {
    for ip in $1; do
      hex=$(echo "$ip" | awk -F. '{printf "%02X%02X%02X%02X",$4,$3,$2,$1}')
      est=$(cat /proc/net/tcp /proc/net/tcp6 2>/dev/null | \
            awk -v h="$hex" '$4=="01" && index($3,h){c++} END{print c+0}')
      [ "${est:-0}" -gt 0 ] && return 0
    done
    return 1
  }
  state_now() {
    kbps="$1"; peers=$(peers_0x2)
    if [ -z "$peers" ]; then echo NONE; return; fi
    if sock_to_peer "$peers"; then echo SESSION; return; fi
    if [ "${kbps:-0}" -ge "$THRESH_KB" ]; then echo SESSION; return; fi
    echo CLIENT
  }
  restart_carlink() {
    am force-stop "$PKG" 2>/dev/null
    sleep 1
    am start-foreground-service -n "$PKG/.CarLinkService" 2>/dev/null \
      || am startservice -n "$PKG/.CarLinkService" 2>/dev/null \
      || monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  }

  stuck=0; last_fix=0; had_phone=0; armed=0; arrival_ts=0; kicks=0
  while true; do
    kbps=$(throughput_kbps)
    state=$(state_now "$kbps")
    now=$(date +%s)

    if [ "$state" = "NONE" ]; then
      had_phone=0; armed=0; stuck=0; kicks=0; continue
    fi

    # phone just joined the hotspot
    if [ "$had_phone" = "0" ]; then
      had_phone=1; arrival_ts=$now; armed=1; kicks=0
      sleep "$SETTLE"
      k=$(throughput_kbps); s=$(state_now "$k")
      el=$(( $(date +%s) - arrival_ts ))
      if [ "$s" = "CLIENT" ]; then
        restart_carlink; kicks=1
        echo "$(date) ARRIVAL silent (${k}KB/s) -> kick at ${el}s" >> "$LOG" 2>/dev/null
        last_fix=$(date +%s)
      else
        echo "$(date) ARRIVAL live (${k}KB/s) at ${el}s" >> "$LOG" 2>/dev/null
      fi
      stuck=0; continue
    fi

    # first time we see a live stream after arrival -> record how long it took
    if [ "$armed" = "1" ] && [ "$state" = "SESSION" ]; then
      el=$(( now - arrival_ts ))
      echo "$(date) CONNECTED after ${el}s (${kbps}KB/s, kicks=${kicks})" >> "$LOG" 2>/dev/null
      armed=0
    fi

    # backstop for a genuinely silent screen mid-use
    case "$state" in
      CLIENT) stuck=$(( stuck + 1 )) ;;
      *)      stuck=0 ;;
    esac
    if [ "$stuck" -ge "$STUCK_SECS" ] && [ $(( now - last_fix )) -ge "$COOLDOWN" ]; then
      restart_carlink
      echo "$(date) STUCK ${stuck}s (${kbps}KB/s) -> restarted" >> "$LOG" 2>/dev/null
      last_fix=$now; stuck=0; armed=1; arrival_ts=$now; kicks=$(( kicks + 1 ))
    fi
  done
) &
