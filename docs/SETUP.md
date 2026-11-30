# Installation and connections

[Back to Smart-Phoenix](../README.md) · [User guide](GUIDE.md) · [Development](DEVELOPMENT.md)

[Quick start](#quick-start) · [Wi-Fi & Tailscale](#wi-fi--tailscale) · [Updates](#updates) · [FAQ & troubleshooting](#faq--troubleshooting)

## Quick start

### 1. Build/install Smart-Phoenix from this checkout

Smart-Phoenix is a fork and has no published release downloads yet. These setup scripts install from the local source tree; they do not fetch upstream PhoneBox binaries.

**Windows 10/11** (PowerShell, normal user):

```powershell
.\setup.ps1                 # install desktop agent from this checkout
.\setup.ps1 -Apk            # build/install APK over USB as well
.\setup.ps1 -Autostart -Apk  # optional login startup and APK
```

For a packaged Windows installer use `BUILD-WINDOWS-INSTALLER.bat`. To run the complete test/build pipeline, use `BUILD-ALL.bat`.

**Linux/macOS**:

```sh
./setup.sh                    # build and install local agent
./setup.sh --autostart --apk   # optional login startup and phone app
```

Requires .NET 10 SDK; Android APK installation/build requires Android SDK, Java 17+ and adb. Optional system helpers are described below. The agent is installed for the current user, and settings/pairings are kept on reinstall.

The default release updater is disabled. Configure your own Smart-Phoenix GitHub release repository in Settings before enabling updates; do not select upstream PhoneBox releases.

### Setup options

| Windows (`setup.ps1`) | Linux/macOS (`setup.sh`) | Meaning |
|---|---|---|
| `-Apk` | `--apk` | Build/install the Android panel over USB |
| `-BuildApk` | — | Force APK rebuild when used with `-Apk` |
| `-Autostart` | `--autostart` | Start at login |
| `-Serial <id>` | `--serial <id>` | Select a phone when several are connected |

Read [`setup.ps1`](../setup.ps1), [`setup.sh`](../setup.sh), and the platform installer scripts before running them if you want to review the actions. They invoke local source builds only.

### Local-build warnings

- Windows desktop binaries are unsigned unless you configure your own signing. SmartScreen/antivirus may warn about locally built executables.
- Android release builds fall back to the debug signing key when no private release key is configured. Do not distribute that APK as a production release; use a private signing key for releases.
- USB debugging gives the computer you authorize control over the phone. Authorize only trusted computers.
- The desktop agent can launch processes and manage system/media controls. Keep its settings listener bound to loopback; do not expose the local settings port to a network.

### 2. Connect the phone

- **Over USB** (recommended): it wakes the phone on plug-in, updates the app and falls back to USB when Wi-Fi drops.
  The phone needs Android 5.0 or later (Android 6 or later recommended) with USB debugging turned on:
  1. *Settings › About phone*: tap *Build number* seven times (on Xiaomi, Redmi and POCO: *MIUI version* or *OS
     version*).
  2. *Developer options*: turn on *USB debugging*. On Xiaomi, Redmi and POCO (MIUI / HyperOS), also turn on
     *Install via USB* and *USB debugging (Security settings)*, then **restart the phone**: without the second switch
     MIUI refuses the wake-up and keep-awake commands, and it only takes effect after a restart.
  3. Plug the phone in with a data cable and answer *Allow USB debugging?* with *Allow*. On MIUI, installing the
     app over USB also asks for a confirmation on the phone (on some versions for updates too), and the install is
     cancelled (`INSTALL_FAILED_USER_RESTRICTED`) if nobody answers it in time.

  Setup installs the app, or use *Settings › General › Install the phone app* later. Then the phone wakes up and
  opens the panel whenever it is plugged in.
- **Over Wi-Fi only**, with no developer options or adb: build the APK locally with `BUILD-APK.bat` (Windows) or Gradle,
  then install it on the phone. On the computer turn on *Settings › General › Wi-Fi & Tailscale*, click **Pair a phone over Wi-Fi**
  and scan the QR code (see [Wi-Fi & Tailscale](#wi-fi--tailscale)).

The settings are at <http://127.0.0.1:8765>, on Windows also from the tray icon.

### Other ways to install

- **Windows:** `scripts/install.ps1` installs from the local source checkout; `BUILD-WINDOWS-INSTALLER.bat` builds a self-contained Windows x64 installer.
- **Linux/macOS:** `scripts/install.sh` builds and installs for the current system. `scripts/build.sh` creates local Linux tarballs or macOS DMGs.
- **Android:** `BUILD-APK.bat` builds debug and release APKs on Windows. The release APK uses a debug key unless a private signing key is configured; do not publish it as a production build.
- **Full pipeline:** `BUILD-ALL.bat` runs tests and builds both APK and Windows installer on Windows.

No Smart-Phoenix release downloads are published yet. All builds are from this checkout, and automatic update checks remain off until a fork release repository is configured.

### Stop and start the agent

On Windows, use **Quit** in the tray menu. Start it again from the Start Menu (search for **Smart-Phoenix**); with
**Start with Windows** on, it also starts at the next sign-in.
On Linux, setup installs a systemd user service named `smart-phoenix` (no sudo needed):

```sh
systemctl --user stop smart-phoenix            # off until the next login; start / restart / status work the same way
systemctl --user disable --now smart-phoenix   # off, and no longer started at login (enable --now turns both back on)
```

On macOS, `launchctl unload ~/Library/LaunchAgents/net.oxog.smart-phoenix.agent.plist` stops it, and `launchctl load`
with the same path starts it again. While the agent is off, the phone shows that it is offline and reconnects by
itself once the agent runs again.

### Uninstall

```powershell
& ([scriptblock]::Create((.\scripts\uninstall.ps1))) # add -Purge -Apk
```

```sh
./scripts/uninstall.sh   # add --purge --apk
```

Without options it removes the program and the start-at-login entry and keeps the settings. `-Purge` / `--purge` also
deletes the settings, and `-Apk` / `--apk` removes the app from the connected phone.

If you uninstall Smart-Phoenix while **power standby** is on, the phone may keep *stay awake while charging* switched off.
Turn standby off first (**Settings › General › Display › Power standby: Off**), which puts the setting back. If it is
already off, turn *Stay awake* back on in the phone's Developer options, or run
`adb shell settings put global stay_on_while_plugged_in 7` (use your own value if it was different).

### What works where

<details><summary><b>Full platform compatibility</b></summary>

| | Windows | Linux | macOS |
|---|---|---|---|
| CPU, RAM, network, disks, ping | ✓ | ✓ | ✓ |
| CPU temperature | LibreHardwareMonitor | ✓ (hwmon) | — |
| CPU power | LibreHardwareMonitor | RAPL, where the agent may read it (most distributions allow only root) | — |
| GPU load, VRAM, temperature | Any vendor (Windows GPU counters); NVIDIA adds power, fan and clocks (`nvidia-smi`), AMD / Intel add them with LibreHardwareMonitor | NVIDIA (`nvidia-smi`), AMD (`amdgpu` sysfs), Intel (`i915` / `xe`: load and clock) | Apple silicon (`ioreg`) |
| Now playing + controls | ✓ (apps in Windows' media controls) | ✓ (MPRIS via `playerctl`) | System media, including browser video, with `nowplaying-cli`; Spotify and Music fallback |
| Volume | ✓ | ✓ (`wpctl` / `pactl`) | ✓ |
| Control Deck: audio devices, microphone, per-app volume | ✓ | ✓ (`pactl`) | — (system output only) |
| Control Deck: display brightness | ✓ (DDC/CI, laptop panel) | KDE Plasma 6.2 or later (its own brightness service: laptop panel and external monitors) | — |
| Processes, end one / all | ✓ | ✓ (your own) | ✓ (your own) |
| App icons | ✓ | ✓ (icon theme; SVG-only icons, as most KDE and GNOME apps have, need `rsvg-convert` from `librsvg2-bin` or ImageMagick) | ✓ (app bundles) |
| Shortcuts, lock, screen off | ✓ | ✓ (`loginctl`; screen off: `xset` on X11, `kscreen-doctor` on KDE Plasma Wayland, Mutter over D-Bus on GNOME Wayland) | ✓ (`open`, `pmset`) |
| Command widgets | PowerShell | bash | zsh |
| Claude / Codex quotas & sessions, GitHub, webhooks | ✓ | ✓ | ✓ (Claude token from the Keychain) |
| Tray icon | ✓ | — (settings in the browser) | — |
| Start at login | Startup folder | systemd user service | launchd agent |

On Windows, Now playing shows the apps that appear in Windows' own media controls (the panel above the volume in Quick Settings): Spotify, browsers, Media Player and most streaming apps. A player that does not report itself there, such as VLC 3, stays blank on the phone. While no other app is in those controls, play / pause sends the keyboard's media key, which such a player may act on (VLC does when its media keys are global hotkeys or it is in front), but the phone cannot tell whether it plays.

On macOS, `nowplaying-cli` supplies system media metadata and cover art. The agent labels matching Safari or Chrome tabs as YouTube or YouTube Music. The progress bar advances from the last position supplied by macOS; Safari may report an outdated starting position. Volume follows the selected system output. When macOS does not expose its volume, an optional `m1ddc` installation can read it from a compatible display; display volume is read only in Smart-Phoenix. Unsupported outputs show `n/a`. Apple silicon GPU usage comes from IORegistry when macOS exposes it; temperature, power and VRAM figures may remain unavailable.

</details>

Optional extras that light up more widgets: the [GitHub CLI](https://cli.github.com) (`gh auth login`), Claude Code,
Codex, and [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server
running for CPU temperature and, on AMD and Intel graphics cards, the hot spot, memory temperature, board power in
watts, fan speed and clocks. Without it Windows still reports any GPU's load, VRAM, temperature and power share; NVIDIA
cards get the full set from `nvidia-smi`. A PC with two GPUs (a graphics card and the processor's integrated one) shows
both: the card is the main GPU, the GPU details widget can show either.

#### LibreHardwareMonitor on Windows

Smart-Phoenix reads LibreHardwareMonitor's sensor list from `http://127.0.0.1:8085/data.json` by default.

1. Download the latest release from
   [LibreHardwareMonitor's releases](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/releases), unzip it
   to a folder of its own and start `LibreHardwareMonitor.exe` **as administrator** (CPU temperatures and several GPU
   sensors need it).
2. In its menu choose **Options › Remote Web Server › Run**. If you use a different port, set the same port in
   the **LibreHardwareMonitor** section below the preview in Smart-Phoenix Settings › Pages, then click **Save**.
3. Check `http://127.0.0.1:<port>/data.json` in a browser on the PC. Smart-Phoenix shows the CPU temperature, package power
   and extra GPU values as your hardware reports them. If the previous port was unavailable, the next reading can take
   up to 30 seconds.
4. To keep it running: **Options › Start Minimized**, **Minimize To Tray** and **Run On Windows Startup**.

Smart-Phoenix reads NVIDIA cards with `nvidia-smi` as well, one long-running process. If your screens go black for a moment
while Smart-Phoenix runs (some drivers do that while `nvidia-smi` asks the card), turn off **Read NVIDIA cards with
nvidia-smi** in the same section: `nvidia-smi` is then never started, and LibreHardwareMonitor, or Windows' own GPU
counters, supply the GPU readings.

The web server answers on every network the PC is on. If Windows Firewall asks, Smart-Phoenix only needs it on this
computer, so you can leave the network access unchecked. Menu names are those of recent LibreHardwareMonitor versions
and may differ slightly in older ones.

## Wi-Fi & Tailscale

Wi-Fi is off by default. To turn it on:

1. Open the settings page on the PC: click the tray icon, or go to `http://127.0.0.1:8765` in a browser.
2. In **General**, scroll down to **Wi-Fi & Tailscale** and turn on **Let the phone connect without the USB cable**.
3. Click **Save**, then **Restart to apply** at the top of the page. The line next to **Pair a phone over Wi-Fi**
   says "Listening on port 8766" once it works.
4. Allow Smart-Phoenix through the firewall when Windows asks.

Then pair the phone in one of two ways:

- **Without a cable:** click **Pair a phone over Wi-Fi**. The window shows a QR code that downloads the app and one
  that pairs. Scan the second with the phone's camera, open the link and tap **Open in Smart-Phoenix**; the phone asks you
  to confirm a code that the window also shows. No developer options, USB debugging or adb needed. The QR code holds
  the PC's addresses, its certificate fingerprint and a one-time code (5 minutes, single use), never the key itself.
  A phone paired this way only uses Wi-Fi: plugging it into the PC does not wake it or open the panel, there is no
  USB fallback when Wi-Fi drops, and app updates are installed from the release page instead of over USB.
- **Over USB:** plug the phone in once.

Either way the phone gets the PC's addresses, a secret key and the fingerprint of the agent's self-signed TLS
certificate, and trusts only that certificate. With USB, when the cable is unplugged it switches to
`https://<pc>:8766` automatically and back to USB when it is plugged in again; the status line shows which one it
uses.

- The phone and the PC need to be on the same network. If they are not (separate Wi-Fi networks, another
  building…), install [Tailscale](https://tailscale.com) on both: the agent offers its Tailscale address too.
- Windows Firewall asks once when Wi-Fi is turned on; allow it for the network types you use.
- The screen stays on, so the phone still needs a charger — just not necessarily the PC.

With several computers (each paired once over USB), the page overview on the phone lists them and switches between
them over Wi-Fi.

## Updates

Automatic update checks and installs are disabled by default in this fork. The agent does not contact upstream PhoneBox release servers. If you publish Smart-Phoenix releases, configure the repository under **Settings › General › Updates**, then enable update checking. Only use your own releases, signed with the same Android signing key as the installed app.

For now, update locally by rebuilding and reinstalling from this checkout: Windows `BUILD-ALL.bat` or `setup.ps1`; Linux/macOS `setup.sh`. Settings and pairings remain in the user configuration folder.


## FAQ & troubleshooting

<details><summary><b>The panel says "PC not connected".</b></summary>

Is the agent running (tray icon)? Run `adb devices`: the phone must be listed as `device`, not `unauthorized` —
accept the USB debugging prompt on the phone. If several devices are connected, pick the phone under
**Settings › General › Phone connection**. Over Wi-Fi, check that Wi-Fi is enabled on the agent, pair with the
QR code or over USB, and allow the agent through the firewall for your private network.

If `adb devices` itself doesn't answer, the adb server is hung. The agent tries to restart a local adb server that has
been hung for a minute, which also ends other tools' adb sessions (Android Studio, scrcpy). It doesn't while the phone
app is being installed, or when `ADB_SERVER_SOCKET` or `ANDROID_ADB_SERVER_ADDRESS` points adb at a server on another
machine, and it tries at most once every 5 minutes. It ends the server's process, found with `netstat` on Windows and
`lsof` (or `ss` on Linux) elsewhere. When `agent.log` says the process couldn't be found and it is "only asking it to
stop", the agent could only send `adb kill-server`, which a hung server may ignore: the restart may not have happened.

To recover at once from a local adb server, end `adb.exe` in Task Manager (`pkill adb` on Linux and macOS):
`adb kill-server` asks the server itself, so a hung one may not answer it. With `ADB_SERVER_SOCKET` or
`ANDROID_ADB_SERVER_ADDRESS` pointing at another machine, restart the adb server on that machine instead.
</details>

<details><summary><b>Xiaomi, Redmi or POCO: the phone doesn't wake, or the app won't install over USB.</b></summary>

When `agent.log` keeps saying `failed to wake phone … ADB exited with code 255` while the phone stays connected, or
adb reports `Injecting to another application requires INJECT_EVENTS permission`, MIUI is probably blocking input and
settings changes over adb: turn on *Developer options › USB debugging (Security settings)* and **restart the phone**;
the switch has no effect until then. (Code 255 alone can also mean the USB connection dropped; see the next entry.) MIUI may ask you to sign in to a Mi account to turn it on.

When an install over USB ends with `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user`, either MIUI asked
for a confirmation on the phone and nobody answered it in time, or installs over USB are restricted on the phone
(*Install via USB* alone doesn't lift that; look for *USB installation management* or a similar entry in MIUI's
security or permissions settings, as the name varies by version). Install again and confirm on the phone, or copy the APK to
the phone (`adb push Smart-Phoenix-<version>.apk /sdcard/Download/`, with `-s <serial>` from `adb devices` when more
than one device is connected), check it against the release's
`SHA256SUMS-<version>.txt`, and install it
from the phone's file manager.
</details>

<details><summary><b>The phone keeps dropping off USB.</b></summary>

The panel carries on over Wi-Fi when Wi-Fi is on, and **Settings › General › Phone connection** says what the phone
itself sees: if it is charging but has no USB data connection, the cable or the port only carries power — try another
cable, or a port straight on the computer instead of a hub or a front-panel port. Updates of the phone app need USB.

On some Samsung phones the USB data link restarts each time charging stops, starts or changes speed, and adb sees
the phone go away for a few seconds. **Protect battery** (charging stops at 85 % and starts again below it) does
this every few minutes, and fast charging can too. Turning Protect battery off made the drops rare on a Galaxy A31
(Android 11), but not gone ([#410](https://github.com/ersinkoc/phonebox/issues/410)); there, Wi-Fi with the phone on
a charger of its own works without drops.
</details>

<details><summary><b>Some widgets show "—" or "No data".</b></summary>

GPU values come from Windows itself (the temperature, as in Task Manager, needs Windows 10 2004 or later and a WDDM 2.4 driver), `nvidia-smi` for NVIDIA cards, `amdgpu` sysfs on Linux, an Intel card's DRM usage counters on Linux, or IORegistry on Apple Silicon. An Intel card's load on Linux needs a kernel whose driver exposes busy counters in fdinfo (`i915` from kernel 5.19, `xe`); a card whose programs never report them shows no load. A program that starts using the GPU is picked up within about 30 seconds and counts from the reading after that, and programs of other users are counted only when Linux lets the agent read them (normally as root or with `CAP_SYS_PTRACE`). The GPU hot spot and an AMD or Intel card's watts, fan and clocks need LibreHardwareMonitor. Windows CPU temperature needs LibreHardwareMonitor's web server,
GitHub needs `gh auth login`, quotas and sessions need Claude Code / Codex to have been used on this PC.
</details>

<details><summary><b>On Android 5 or 6, the weather says "Weather unavailable".</b></summary>

The weather and air quality come straight from Open-Meteo over HTTPS, and Android before 7.1.1 doesn't trust the
certificate authority its certificate chains to (Let's Encrypt's ISRG Root X1). Download `isrgrootx1.pem` from
[letsencrypt.org/certificates](https://letsencrypt.org/certificates/), rename it to `isrgrootx1.crt`, and install it
under **Settings › Security › Install from device storage**. The panel itself talks to the computer and is not
affected. Thanks to [phongnguyen2277](https://github.com/phongnguyen2277) for finding this (#184).
</details>

<details><summary><b>On an x86 tablet the panel asks for a newer WebView, and the Play Store has none.</b></summary>

Some older tablets have an Intel (x86) processor, such as the Galaxy Tab 3 10.1 (GT-P5200). On the one we tried, the
Play Store offered no WebView or Chrome newer than 101, below the 105 the panel needs to scale widgets. On a rooted
device running LineageOS 14.1 (Android 7), LineageOS's own x86 WebView can replace the system one:

1. Take `webview.apk` from the commit with
   [WebView 119.0.6045.134](https://github.com/LineageOS/android_external_chromium-webview_prebuilt_x86/tree/91c9fde9772f760daebb73402e5f3dce9808f427)
   (the APK is stored with Git LFS). 119 is the last Chromium for Android 7: from 120 on, WebView needs Android 8.0
   (API 26), and the newer builds on that repository's default branch will not run on Android 7.
2. Keep a copy of `/system/app/webview/webview.apk`, put the new APK in its place and restart the tablet.
   `adb install -r` cannot do this, because the new APK is signed with a different key than the system one.
3. On Android 7 to 9, Chrome can be the active WebView, and then replacing the system one changes nothing. Open
   **Developer options › WebView implementation**, pick *Android System WebView* (or disable Chrome), and check that
   the version is 105 or later under **Settings › Apps › Android System WebView**; the panel's update notice also
   goes away.

This worked on a GT-P5200 with LineageOS 14.1 (Android 7.1.2), where Chrome 101 is installed next to it. Without root
there is no newer WebView for these devices.
</details>

<details><summary><b>I want the volume keys to change the phone's volume.</b></summary>

Turn off **Settings › General › Display › The phone's volume keys switch pages**.
</details>

<details><summary><b>The update was not installed on the phone.</b></summary>

App updates need USB (Android installs them through adb without a prompt). They also need to be signed with the same
key as the installed app — if you built the app yourself, keep using your own release key.
</details>

<details><summary><b>Can I use it without root?</b></summary>

Yes. Smart-Phoenix needs no root on the phone and no admin rights on the PC.
</details>
