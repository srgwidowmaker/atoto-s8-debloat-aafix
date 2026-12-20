# ATOTO S8 Ultra (Gen 3): debloat + fix for wireless Android Auto not connecting on the first try

Let me get this out of the way first: **I have no idea what I'm doing.** I'm not a developer and I'd never rooted anything before this. Claude (the AI) figured all of this out and fixed it for me. I just did what it told me, flashed stuff, and sent it screenshots when things didn't work. So if you ask me something technical, I'm probably going to have to go ask Claude.

Here's the problem I had. You start the car, Android Auto sits on "Waiting for the device to connect" forever, and you end up force closing Car Link or rebooting the unit before it finally connects. It happened with my last three phones, so it was the head unit, not the phone.

I don't know if every S8 does this. But I've seen a ton of people on Facebook and Reddit complaining about the exact same Car Link issue, so I figured I'd share what fixed mine. While we were in there, Claude also helped me shut off a bunch of ATOTO's phone-home and tracking apps.

To be clear about how it worked: Claude didn't run on the head unit. I sent it the firmware zip and screenshots from the unit, it dug through the firmware and wrote the scripts, and I did the flashing and testing in my car. It took a lot of back and forth before it was solid.

**Heads up:** rooting can brick your unit. I'm not responsible if it does, and like I said, I'm not an expert. This worked on my exact unit and firmware below. Check yours matches before you flash anything.

---

## My exact unit

- **ATOTO S8 Ultra, 3rd gen**
- Platform: FYT 6315, Unisoc UIS7862 chip, Android 13
- Firmware: OS 2025-11-17, APP 2025-11-24
- Firmware file I installed: `S8UN-3031-新屏-英文-APP20251124-OS20251117.zip`

Check yours under **Settings > System info**. If yours is a different S8 (Gen 2, Pro, Premium, Standard, etc), it might still be a UIS7862 unit, but I can only vouch for mine. **If yours doesn't say UIS7862 / FYT, stop.** The root tool is chip specific and the wrong one can brick it.

---

## What's in here

```
modules/
  carlink_aafix_v6.zip    <- the Android Auto fix
  atoto_debloat_v2.zip    <- turns off the junk apps
src/                      <- same modules unzipped, so you can read the scripts
```

Both are tiny shell scripts. Read them before you install them, that's why the source is in here.

---

## Do I need the firmware?

**No, you don't need it to root or install these modules.** The root tool goes on a USB stick by itself.

The only reason to have your firmware is as a backup. If something goes sideways, reflashing stock firmware over USB is how you get your unit back. I'm not posting it here because it's ATOTO's file and it's way too big for GitHub anyway. ATOTO builds firmware per unit, so email **support@myatoto.com** with your model and serial and they'll send you the right one. Grab it before you start.

---

## What I found

### The Android Auto thing

This was the big one. Here's what's really happening when it hangs:

- Your phone *does* connect to the unit over Bluetooth.
- Your phone *does* join the unit's Wi-Fi hotspot (AndroidAP_xxxx). You can see it on the phone.
- The part that hangs is the very last step, where the Car Link app (`com.syu.carlink`) starts the Android Auto session.

The copy of Car Link that launches when the unit boots or wakes up basically loses a race with the Wi-Fi and gets stuck. A fresh copy of Car Link connects every single time. That's why force closing it always fixed it.

It's not your phone, and it's not the unit "remembering" an old phone. It happens after a full cold boot too. It's just Car Link.

So the fix does what we've all been doing by hand. It watches for your phone to show up on the hotspot, and if Android Auto doesn't actually start, it restarts Car Link for you.

### The bloat / phone-home stuff

These are what I turned off. To be clear, I'm going off what each app is and what permissions it has. **I haven't done a packet capture yet**, so I'm not saying any of this is proven spyware. It's stuff that phones home that I don't want running in my car.

| Package | What it is |
|---|---|
| `org.atoto.gps` | "TrackHU" location tracker. Not the actual GPS, your maps still work fine. |
| `com.abupdate.fota_demo_iot` | Adups over the air updater. Adups has a sketchy history of collecting data on cheap Android stuff. |
| `android.rockchip.update.service` | Leftover Rockchip updater |
| `com.atoto.speechtotext` | DriveChat speech to text |
| `com.aidl.atoto.store` | FindApps store |
| `com.atoto.carsysteminfo` | "Web Resources" system info reporter |
| `com.atoto.keepaliveservice` | Keeps all of ATOTO's background stuff running |
| `com.envo.monoauth` | Third party auth/licensing thing |

I also turned off these because I don't use them. **Yours might be different**, so take out anything you use (see the install section):

| Package | What it is | Keep it if... |
|---|---|---|
| `net.easyconn` | CarbitLink phone mirroring | you mirror your phone instead of using AA |
| `com.ex.dabplayer.pad` | DAB radio | you're outside the US and actually have DAB |
| `com.syt.tmps` | Tire pressure display (also has Umeng analytics in it) | you have ATOTO's TPMS sensors |
| `net.esimx.lpaui` | EIOTCLUB eSIM | you run a SIM card in the unit |
| `org.prowl.torque` | Torque OBD gauges | you use an OBD dongle |
| `com.atoto.light` | LumiAuto ambient lights | you have the lighting kit |
| `com.spotify.music`, `com.pandora.android` | Preinstalled Spotify/Pandora | you'd rather not reinstall fresh from Play Store |

**Stuff I did NOT touch:** any of the camera apps (DVR, WRC, HDMI-IN, backup cam), anything starting with `com.syu.` (that's the core of the unit, radio, CAN bus, steering wheel controls, Bluetooth, Car Link, etc), SystemUI, Settings, or the launcher. Don't disable those.

---

## How to do it

### What you need

- A USB stick formatted FAT32
- A file manager on the unit. I used Amaze File Manager. Magisk needs one to pick zip files and you'll want it to check the logs.
- Your firmware from ATOTO as a backup (see above)
- About an hour, don't rush it

### 1. Root it

I used **UniversalRoot by gordgelin** (v3, comes with Magisk 28.1). It's his tool, so go get it from his post in the XDA FYT thread instead of me reuploading it:

https://xdaforums.com/t/general-fyt-based-spreadtrum-uis7862-s-unisoc-ums512-uis8581a-sc9863-q-a-mods-tips-firmware.4396339/

Search the thread for "UniversalRoot". Then:

1. Extract the whole thing onto the root of your FAT32 USB stick.
2. Unplug every other USB device from the head unit. Everything.
3. Plug in the stick and wait. The unit reboots by itself and does its thing.
4. When you see green text that says "Update sucess! Pls remove device", wait 5 seconds and pull the stick.
5. Let it boot up, then open the Magisk app.

### 2. Finish setting up Magisk

- Magisk will say "Requires Additional Setup". Hit **Direct Install**, then reboot.
- Magisk wants internet to update. If you don't have a hotspot (I don't), just install the Magisk APK from the USB stick.
- If you get "No app found to handle this action" when picking a zip later, that means you need a file manager. Install Amaze or any other one.

### 3. Pick what to debloat (optional but do it)

Unzip `atoto_debloat_v2.zip`, open `service.sh` in any text editor, and delete the line for any app from the optional list that you actually use. Zip the contents back up (the files, not the folder they're in) and use that one.

If you use everything on the optional list, just delete all those lines and you'll only be killing the telemetry stuff.

### 4. Install the modules

1. Put both zips on the USB stick (or download them straight to the unit).
2. Magisk > Modules > Install from storage. Pick one, let it install, then do the other.
3. Reboot.

That's it.

### 5. Make sure it worked

Open these in your file manager (you'll need root browsing turned on):

`/data/local/tmp/atoto_debloat.log` shows each app as `disabled`, `absent` (your firmware doesn't have it, no big deal) or `FAILED`.

`/data/local/tmp/carlink_aafix.log` shows what the AA fix did every time you got in the car. Something like:

```
ARRIVAL silent (0KB/s) -> kick at 2s
CONNECTED after 9s (450KB/s, kicks=1)
```

That means your phone joined, Android Auto didn't start on its own, it restarted Car Link, and you were connected 9 seconds later.

---

## How the AA fix actually works

It's a small script that runs as root in the background. Every second it checks two things:

1. **Is my phone on the hotspot?** It looks at `/proc/net/arp` for a connected device.
2. **Is Android Auto actually running?** Android Auto constantly streams the screen to the unit, so when it's working there's always data flowing over Wi-Fi. When it's stuck on "Waiting for device" there's almost nothing. So if there's 10 KB/s or more going over Wi-Fi (or an open connection to the phone), it's working.

Then:

- **Phone just showed up?** It waits a second. If Android Auto still isn't streaming, it restarts Car Link once.
- **Phone's been there 5 seconds with nothing streaming?** Backup plan, restart Car Link again. Won't do this more than once a minute so it can't get stuck in a loop.
- **Android Auto is streaming?** Leaves it alone. It won't touch a working connection.

"Restart Car Link" is literally just `am force-stop com.syu.carlink` and starting it back up, same as you doing it by hand.

Fun fact, my first few versions of this only looked for an open connection to the phone. Turns out once Android Auto connects it moves its data over to Wi-Fi Direct where that check couldn't see it, so the script thought a working connection was stuck and kept restarting it. Checking for actual data flowing fixed that.

### Tweaking it

These are at the top of `service.sh` if you want to mess with them:

- `SETTLE=1` how many seconds to wait after your phone shows up before checking
- `STUCK_SECS=5` how long it can sit silent before the backup restart
- `COOLDOWN=60` minimum seconds between backup restarts
- `THRESH_KB=10` how much data counts as "Android Auto is working"

If your log ever shows it restarting while AA is clearly working fine, lower `THRESH_KB`.

---

## Undoing it

**AA fix:** turn it off or remove it in Magisk and reboot. Done.

**Debloat:** this one's a little different. Removing the module does NOT bring the apps back, they stay turned off. To get one back, go to Settings > Apps, show system apps, find it and hit Enable. Or if you want them all back, run this in a root terminal *before* removing the module:

```
sh /data/adb/modules/atoto_debloat/revert_debloat.sh
```

**Root:** reflash your stock firmware from ATOTO.

**Firmware updates:** if ATOTO pushes an update and you install it, it'll most likely wipe root and both modules. Just reroot and reinstall the zips. (The debloat turns off the updater apps anyway, so it shouldn't happen on its own.)

---

## Stuff I still want to do

- **Packet capture** to see what the unit still talks to when it's just sitting there. That'll show if anything in the system itself is still phoning home.
- **Dig through the /oem and vendor partitions.** Someone on r/ATOTO said that's probably where the nastiest stuff is and they're probably right. I've only turned off apps so far.
- **Block it at the network level** with AdAway (systemless hosts) or AFWall+ so anything I missed can't get out.
- **Faster first connect.** It connects reliably now, but the hotspot can still take a bit to come up. I suspect it's landing on a 5 GHz channel that has to scan for radar before it can be used. Forcing a different channel might speed it up a lot.

If you try this on your S8 or another FYT 7862 unit, open an issue and post your firmware version and how it went. Package lists from other firmware versions would be really helpful too.

---

## Thanks

- **gordgelin** for UniversalRoot. Go buy him a beer.
- **topjohnwu** for Magisk
- **Amaze File Manager**
- **Claude**, which honestly did all the actual work here
