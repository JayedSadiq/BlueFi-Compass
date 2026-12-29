<!-- BEFORE PUBLISHING: replace YOUR_GITHUB_USERNAME with your real GitHub username (see docs/GITHUB_SETUP_GUIDE.md). -->
<div align="center">
  <img src="docs/assets/banner.webp" alt="BlueFi Compass — dual-band Wi-Fi and Bluetooth LE security lab on ESP32-C5 N16R8" width="100%" />

  <h1>BlueFi Compass</h1>
  <p><strong>All-in-one Wi-Fi and Bluetooth LE security research workstation on one ESP32-C5 N16R8 board.</strong></p>
  <p>Built for the BUET CSE <em>Cybersecurity &amp; Ethical Testing</em> course by <strong>Jayed Sadiq</strong>.</p>

  <p>
    <a href="https://github.com/YOUR_GITHUB_USERNAME/BlueFi-Compass/releases"><img src="https://img.shields.io/github/v/release/YOUR_GITHUB_USERNAME/BlueFi-Compass?label=release&color=c9f75f" alt="Latest release" /></a>
    <img src="https://img.shields.io/badge/target-ESP32--C5%20N16R8-blueviolet" alt="Target ESP32-C5 N16R8" />
    <img src="https://img.shields.io/badge/radio-2.4%20GHz%20%2B%205%20GHz%20Wi--Fi%20%2B%20BLE-orange" alt="2.4 GHz + 5 GHz Wi-Fi and Bluetooth LE" />
    <img src="https://img.shields.io/badge/framework-Arduino%203.3.12%20%2F%20IDF%205.5.5-00979D" alt="Arduino 3.3.12 / ESP-IDF 5.5.5" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License GPL-3.0" /></a>
  </p>

  <p>
    <a href="#quick-start-flash-free-prebuilt-binaries">Quick Start</a> ·
    <a href="#build-from-source">Build from Source</a> ·
    <a href="#features-and-modules">Features</a> ·
    <a href="#lab-topology-and-settings">Lab Setup</a> ·
    <a href="DEMO_GUIDE.md">Rehearsal Guide</a> ·
    <a href="docs/SCREENSHOTS.md">Screenshots</a> ·
    <a href="docs/GITHUB_SETUP_GUIDE.md">Publishing Guide</a> ·
    <a href="#license-and-source">License</a>
  </p>
</div>

> **Authorized lab use only.** BlueFi Compass is designed for controlled cybersecurity education on your own routers, your own clients, and networks/devices you are explicitly authorized to assess. Every wireless mode runs against the lab APs and test clients you choose.

Current release: **`v11.6.0-lab`**. This page is the clean user and developer reference for that release. Earlier release notes and historical troubleshooting entries are preserved in [`docs/CHANGELOG.md`](docs/CHANGELOG.md); if an older historical note conflicts with this page, this page and the v11.6.0 source code govern.

---

## Why BlueFi Compass?

Most educational ESP32 Wi-Fi tools do one narrow job or depend on a phone/PC bridge for protocol exchanges. BlueFi Compass combines a complete browser dashboard, dual-band Wi-Fi testing, WPS PixieDust processing, packet capture, LAN analysis, defensive monitoring, and an advanced BLE HID/advertising suite on **one ESP32-C5 N16R8**.

- **One browser UI, zero companion app:** a responsive web dashboard with live Overview telemetry, module tabs, Terminal logs, file management, and an API key option for scripts.
- **Real on-device workflows:** Evil Twin candidate passwords are actively tested against the real target BSSID; PixieDust PIN search and M1–M8 key retrieval run on the board itself.
- **Built for the C5 N16R8 hardware profile:** configured for **16 MB flash**, **8 MB PSRAM**, `qio_qspi` memory mode, pinned `pioarduino` / Arduino-ESP32 3.3.x tooling, and PSRAM-first large-buffer allocation so internal DMA SRAM stays available for Wi-Fi and BLE.
- **Single-radio coordination:** `RadioManager` arbitrates radio ownership, pauses background scans when a module owns the radio, and restores management Wi-Fi, HTTP, and DNS after tests.
- **US RF profile:** manual `US` regulatory country policy (`WIFI_COUNTRY_POLICY_MANUAL`) covering 2.4 GHz channels **1–11** and US 5 GHz channel groups for dual-band scanning and monitoring.
- **Persistent evidence:** verified keys, WPS results, and attempt logs survive reboot through LittleFS storage and mirror to microSD where configured.

---

## Screenshots

The images below were rendered from the **actual bundled dashboard HTML/CSS and templates** (`web/` and `data/templates/`) using simulated lab telemetry so no real network credentials appear. Replace them with captures from your own board before presenting if you prefer live photos.

| Overview & RF dashboard | Dual-band 2.4 GHz / 5 GHz scanner |
| :---: | :---: |
| [![Overview dashboard](docs/screenshots/01-overview-dashboard.webp)](docs/screenshots/01-overview-dashboard.webp) | [![Wi-Fi dual-band scanner](docs/screenshots/02-wifi-dual-band-scanner.webp)](docs/screenshots/02-wifi-dual-band-scanner.webp) |
| **On-board PixieDust & WPS recovery** | **Bluetooth LE tools & advertising controls** |
| [![PixieDust WPS tab](docs/screenshots/04-pixiedust-wps.webp)](docs/screenshots/04-pixiedust-wps.webp) | [![Bluetooth LE tools](docs/screenshots/05-bluetooth-le-tools.webp)](docs/screenshots/05-bluetooth-le-tools.webp) |

See [`docs/SCREENSHOTS.md`](docs/SCREENSHOTS.md) for the login screen, Evil Twin controls, Captive Portal controls, account template, and Sniffer AP/client map.

---

## Features and modules

| Module in dashboard | What it provides | Important lab condition / behavior |
| --- | --- | --- |
| **Overview** | Live board health, free heap and PSRAM, flash/LittleFS usage, 2.4 GHz vs 5 GHz mix donut, RF band donut, signal radar, nearby AP summary, defense status and management traffic chart. | Updates independently from heavier tab payloads so a busy worker does not blank the page. |
| **Wi-Fi Scanner & Radio** | Dual-band 2.4/5 GHz scan, channel planner graphs, SSID/BSSID/OUI vendor, security and PMF flags, search and band filter, CSV export, `auto` / 2.4 GHz / 5 GHz band mode controls. | 5 GHz band badges are derived from channel and IE data, never guessed from RX channel bleed. Manual US country policy is re-checked after radio transitions. |
| **Deauth / Disassoc & Rogue AP** | Broadcast/directed legacy management-frame tests, duration/burst controls, same-channel testing with dashboard kept alive, time-sliced off-channel testing, Raw TX self-test. ESP32-C5 raw-frame sanity-check patch is applied automatically at build time. | WPA3 or PMF (`802.11w`) clients cryptographically reject legacy deauth/disassoc frames — this is expected protocol behavior, not a failed send. |
| **Rogue AP / Evil Twin (`portal.wifi`)** | Open clone SSID on the target channel, optional broadcast + directed deauth, auto-learned or manual phone MAC, custom HTML assignment, **real STA password verification against the real BSSID/channel**, wrong-password retry, verified-password persistence, live operator page `/dash`. | An open twin of a saved WPA2 SSID is **not automatically joined** by most phones. For the WPA2 password-verification demo, join phone B to the twin manually; for automatic join, use an owned open lab hotspot target. |
| **Captive Portal** | Two distinct modes: **BlueFi Compass account mode** (Student ID + Password with firmware-side capture and validation) and **display-only mode** (never stores fields). Custom HTML upload and assignment, DHCP Option 114 (`http://portal.wifi/`), HTTP 200 captive-probe responses for Android/iOS/macOS/Windows. | Captive mode turns off the management SoftAP and starts its dedicated open SSID (default `BlueFi_Compass`, or your chosen SSID). Wildcard DNS on UDP 53 persists across SoftAP restarts (v11.6.0 fix). |
| **PixieDust (on-board WPS)** | Real WPS registrar radio exchange (auth/assoc + EAPOL M1/M2/M3), **on-board offline PIN search** (zero nonces, reused E-Nonce, Ralink LFSR, eCos simplest, eCos 25-bit seed, RTL glibc date window, optional deep RTL scan), cooperative 6 ms time-sliced search, automatic M4–M8 continuation to decrypt `EncryptedSettings` and recover the network key, **Known/manual PIN** and fallback PIN modes, on-board cracker self-test. | Target lab AP must have **WPS PIN enabled**, **AP Setup Lock OFF**, WPA/WPA2-PSK (not WPA3-only), and a non-DFS US channel (2.4 GHz ch 1–11 recommended). Strong-random PRNG routers honestly report `Exhausted` rather than a fake PIN. |
| **Sniffer + Targeted Deauth** | Promiscuous management/data MPDU monitoring across US channels, AP/client association table keyed strictly by `(client MAC, AP BSSID)`, passive hidden-SSID visibility, multi-channel client selection, channel-grouped targeted deauth bursts, dashboard time-slice windows. | Off-channel hopping pauses management Wi-Fi and returns it during dashboard windows. Use channel 6 targets for uninterrupted same-channel control. |
| **Clients + NetCut** | IPv4 LAN client discovery over an STA uplink, hostname resolution helpers (mDNS, NetBIOS, SSDP), target selection, VIP exemptions, selective ARP cut controls. | IPv4 ARP only. AP/client isolation, Dynamic ARP Inspection (DAI), DHCP snooping enforcement, or static ARP entries block spoofed ARP by design. Cut mode is not full MITM forwarding. |
| **WPA3 / PMF Test Lab** | Controlled lab frame modes: CSA spoof, EAPOL-Logoff, EAPOL-Start, EAP-Failure, SAE-flood, PMF pressure, and Beacon spam. Useful for demonstrating **why WPA3/PMF defends** against classic attacks. | Run only on owned lab SSIDs. Compare a PMF-enabled/WPA3 result against the legacy WPA2 (PMF off) result for a strong classroom security lesson. |
| **Capture** | Packet capture worker writing a standard capture to LittleFS (`/captures/capture.pcap`) with download support from the dashboard. | Off-channel capture uses the shared radio. Download files before formatting LittleFS. |
| **Extender** | STA uplink to an owned lab AP with SoftAP relay functions, saved network configuration, custom MAC option, and WPS helper support. | Single-radio relay shares airtime between uplink and SoftAP. Stop Extender before running channel-locked Wi-Fi tests. |
| **Defense** | Defensive monitoring dashboard, trusted SSID/BSSID list, rogue AP alerts, management-frame/disconnect spike detection, interference and alert logs. | Useful counterpart to the offensive modules when presenting detection vs. attack trade-offs. |
| **Bluetooth LE (NimBLE)** | Early BLE controller/NimBLE init at boot (radio stays idle until a BLE tool starts), BLE discovery, Apple Continuity/Proximity Pairing, Google Fast Pair, Samsung EasySetup, Microsoft Swift Pair, combined vendor rotation, iBeacon, custom-name BLE Flooder, MAC spoof/random/reset (random identity address), BLE sniffer, Direct Test Mode (DTM) RF jammer, and **BlueDucky**. | ESP32-C5 supports **Bluetooth LE only** (no Classic BT). Modern iOS/Android versions rate-limit repeated pairing popups; verify advertisements with a BLE scanner as well as popups. High-duty DTM jamming degrades Wi-Fi coexistence. |
| **BlueDucky (BLE HID)** | Composite HID keyboard (Report ID 1) + mouse (Report ID 2), pair-once bonding (Just Works Secure Connections) with persistent manager and automatic re-advertising, DuckyScript editor and saved `/ducky/*.txt` scripts (up to 32 KB), prompt-to-keystrokes mode, key release on stop, detailed built-in operating guide. | Pair from the OS Bluetooth menu (not a generic BLE UART app). Host keyboard layout must be **US QWERTY**. If upgrading from a keyboard-only build, forget old bonds on both host and board and tick **Clear old board bonds**. |
| **Files, Settings, Terminal** | LittleFS file browser and uploader, HTML template assignment to Rogue/Captive pages, script/log download, Wi-Fi SSID/password (`8–63` chars for WPA2) and max-client settings, theme/API-key settings, live event log and UART diagnostics. | Uploaded custom HTML is trusted code when viewed in an operator browser. Only upload HTML you wrote or trust. |

### Four flagship workflows (v11.6.0)

1. **Rogue AP with real password verification**
   - Select a scanned AP → **Start evil twin**. The management SoftAP stops and an open twin comes up on the target SSID/channel.
   - Submissions pause deauth briefly while the board tries `esp_wifi_connect` against the real BSSID/channel. Correctness requires real association stability (`WIFI_EVENT_STA_CONNECTED` for at least 1.2 s) or DHCP `GOT_IP`, never a canned timer.
   - Sub-8-character inputs are rejected immediately as invalid WPA/WPA2 passphrase length (and still logged verbatim). A wrong password returns the phone to a retry page and resumes deauth.
   - A correct password shows a success message for 6 s, closes the twin, restores management Wi-Fi/DNS, and lets the phone return to its real saved network profile.
   - Default HTML: `/templates/router_issues.html`, heading `Your <SSID> wifi router has issues (demo).` Student ID is optional in that template.

2. **Captive Portal social experiment**
   - Default account page `/templates/bluefi_account.html` is pure HTML (no JavaScript dependency) and posts to firmware handlers.
   - Validation, capture, unmasked logging, and counters live in firmware, so custom account HTML files keep working as long as their form posts fields to the portal.
   - Wildcard DNS is a dynamically owned `DNSServer*` that is never stopped during mode switches. This avoids the Arduino 3.3.12 / `AsyncUDP::close()` port-53 leak that previously required a reboot after `DNSServer::stop()`.

3. **PixieDust with no phone or PC bridge**
   - Supports WPS PRNG families commonly taught in WPS security labs and covers both checksum and non-checksum vendor PIN halves.
   - The offline cracker runs in cooperative budgeted slices so an open WPS exchange is not starved on the main loop.
   - Recovered PIN and network password are saved unmasked in LittleFS and mirrored to microSD JSONL logs.

4. **HTML template manager & assignment**
   - Upload `.html` templates from **Files** or from the portal cards, assign them to Rogue or Captive mode, and download logs without removing the SD card.
   - All bundled templates in `data/templates/` are embedded at build time and seeded to `/templates` on flash when missing — an app-only update still keeps the built-in templates available.

---

## Hardware, pins and partition map

### Supported hardware

| Item | Specification / setting |
| --- | --- |
| Board / module | **ESP32-C5-DevKitC-1** with **ESP32-C5 N16R8** |
| Flash | **16 MB** Quad-SPI (`board_upload.flash_size = 16MB`, `flash_mode = qio`) |
| PSRAM | **8 MB** in-package QSPI PSRAM (`memory_type = qio_qspi`, `-DBOARD_HAS_PSRAM`) |
| CPU | 240 MHz RISC-V (`board_build.f_cpu = 240000000L`) |
| Wi-Fi | 2.4 GHz and 5 GHz Wi-Fi on one radio; default SoftAP management channel is 2.4 GHz channel 6 unless moved by a module |
| Bluetooth | Bluetooth LE (NimBLE-Arduino 2.6.1); no Bluetooth Classic |
| Flash budget | 4 MB factory application partition (`0x10000`–`0x40FFFF`); filesystem partition at `0x410000` |

The prebuilt `.bin` images are compiled for **ESP32-C5** and a **16 MB flash** layout. They will not boot on an ESP32-C3/S3/C6 or a 4 MB flash board.

### Pins and on-board controls

| Function | Pin / setting | Notes |
| --- | --- | --- |
| microSD Chip Select (CS) | **GPIO6** | Optional SPI microSD module. All tests still mirror logs to LittleFS when no card is mounted. |
| microSD SCK | **GPIO10** | SPI clock |
| microSD MISO | **GPIO9** | SPI data from card |
| microSD MOSI | **GPIO8** | SPI data to card |
| WS2812 RGB status LED | **GPIO27** | Brightness capped at `20/255` using `rgbLedWrite()` (no `digitalWrite()` on the RMT pin). Bench sketch: [`examples/RGBStatusDemo/RGBStatusDemo.ino`](examples/RGBStatusDemo/RGBStatusDemo.ino). |
| BOOT stop / reset input | **GPIO28** (and GPIO0 monitored) | Short press during an active wireless test requests stop and restores management Wi-Fi. Hold for **10 s** to factory-reset configuration. Holding 3–10 s releases an Extender WPS request. |
| Serial console | **UART0, 115200 baud** | `ARDUINO_USB_CDC_ON_BOOT=0`, `ARDUINO_USB_MODE=0`. Monitor the USB-UART bridge port, not only native USB CDC. |

RGB LED quick reference: violet = boot, blue low = idle, cyan = dashboard client ready, amber sweep = Wi-Fi/BLE scan, orange = Rogue AP live, purple = Captive Portal live, red fast blink = deauthing, flashing green = successful test/completion, magenta = BLE vendor/iBeacon spam, indigo = BLE HID active.

### Partition map (`partitions_custom.csv`)

| Partition | Type / subtype | Offset | Size |
| --- | --- | --- | --- |
| `nvs` | `data` / `nvs` | `0x9000` | `0x6000` |
| `phy_init` | `data` / `phy` | `0xf000` | `0x1000` |
| `factory` | `app` / `factory` | `0x10000` | `0x400000` (4 MB) |
| `spiffs` (LittleFS) | `data` / `spiffs` | `0x410000` | `0xBF0000` (~11.94 MB) |

---

## Architecture

```mermaid
flowchart LR
    B[Operator browser / phone] -->|HTTP and JSON on port 80| W[AsyncWebServer and shared port-80 router]
    P[Portal client on portal.wifi] -->|HTTP and wildcard DNS UDP 53| W
    W --> R[RadioManager single-radio ownership arbiter]
    R --> WIFI[Wi-Fi modules: Scan, Deauth, Rogue, Captive, PixieDust, Sniffer, NetCut, WPA3 lab, Capture, Extender, Defense]
    W --> BLE[BLE modules: Scan, Spam, Flooder, Sniffer, DTM Jammer, BlueDucky HID]
    WIFI --> FS[LittleFS + optional SPI microSD logger]
    BLE --> FS
    W --> FS
    M[Early NimBLE init + PSRAM-first allocator] --> BLE
    M --> WIFI
```

Key design invariants in this release:

- One shared port-80 HTTP server and one long-lived wildcard DNS listener serve management, Rogue AP, and Captive modes without duplicating route tables or leaking UDP sockets.
- Single-radio modes are mutually exclusive; radio ownership guards prevent background loops from switching promiscuous mode or channel during WPS, NetCut, Sniffer, or Extender work.
- Large heap allocations prefer 8 MB PSRAM from the start of `setup()` so internal SRAM and DMA-capable memory stay available for Wi-Fi and the early-initialized BLE controller.

---

## Quick Start (flash free prebuilt binaries)

### 1. Download

Get the latest prebuilt package from **[GitHub Releases](https://github.com/YOUR_GITHUB_USERNAME/BlueFi-Compass/releases)** (`BlueFi-Compass-v11.6.0-lab-prebuilt.zip`), or use the `prebuilt/` directory if you cloned the full repository.

### 2. Install `esptool`

You only need Python and `esptool` to flash the prebuilt images:

```bash
python3 -m pip install -U esptool
# Windows PowerShell, if `python` is the installed launcher:
python -m pip install -U esptool
```

Connect the ESP32-C5 over a known data-capable USB cable. Close any serial monitor before flashing.

### 3. Verify download integrity

Inside `prebuilt/`:

```bash
# Linux / macOS
cd prebuilt && sha256sum -c checksums.sha256
```

```powershell
# Windows PowerShell (compare each hash with prebuilt/checksums.sha256)
Get-FileHash prebuilt\*.bin -Algorithm SHA256
```

### 4. Choose a flash mode

| Flash choice | Script (Windows / Linux & macOS) | Writes | Keeps existing LittleFS files? |
| --- | --- | --- | --- |
| **Full clean flash (recommended first flash)** | `prebuilt\flash_full_clean.bat COM5` / `sh prebuilt/flash_full_clean.sh /dev/ttyUSB0` | Merged factory image at `0x0` + `littlefs.bin` at `0x410000` | **No** — LittleFS templates/logs on flash are replaced. microSD files are untouched. |
| **App-only update** | `prebuilt\flash_app_only.bat COM5` / `sh prebuilt/flash_app_only.sh /dev/ttyUSB0` | `firmware.bin` at `0x10000` | **Yes** — settings, custom uploads, and logs stay. Missing bundled templates are seeded at boot. |
| **Factory image only** | `prebuilt\flash_factory.bat COM5` / `sh prebuilt/flash_factory.sh /dev/ttyUSB0` | `firmware.factory.bin` at `0x0` | **Yes** — existing LittleFS remains. |

On Windows, replace `COM5` with your board's serial port (Device Manager → Ports). On Linux/macOS, replace `/dev/ttyUSB0` with the detected port (for example `/dev/ttyACM0` or `/dev/cu.usbserial-*`). If a `.sh` script reports `Permission denied`, invoke it with `sh` as shown or run `chmod +x prebuilt/*.sh`. The `.sh` scripts call `python3 -m esptool`; the `.bat` scripts call `python -m esptool`.

Equivalent direct commands:

```bash
# Full clean: factory app image (includes bootloader/partitions/app) + LittleFS
python3 -m esptool --chip esp32c5 --port /dev/ttyUSB0 --baud 460800 write-flash \
  0x0 prebuilt/firmware.factory.bin 0x410000 prebuilt/littlefs.bin

# App-only update (preserves settings and logs)
python3 -m esptool --chip esp32c5 --port /dev/ttyUSB0 --baud 460800 write-flash \
  0x10000 prebuilt/firmware.bin
```

On Windows use `python -m esptool ... --port COM5 ...`. If `460800` baud is unreliable on your USB cable/bridge, lower it to `115200`.

### Prebuilt image reference

| File | Flash offset | Size in this release | Purpose |
| --- | --- | ---: | --- |
| `bootloader.bin` | `0x2000` | 20,752 B | ESP32-C5 second-stage bootloader |
| `partitions.bin` | `0x8000` | 3,072 B | Compiled partition table |
| `firmware.bin` | `0x10000` | 3,482,432 B | Application image only |
| `firmware.factory.bin` | `0x0` | 3,547,968 B | Merged bootloader + partitions + app (bootloader at `0x2000`, partitions at `0x8000`, app at `0x10000`) |
| `littlefs.bin` | `0x410000` | 12,517,376 B (`0xBF0000`) | LittleFS filesystem image with bundled templates |

### 5. Connect and log in

1. Open a serial monitor on **UART0 at 115200 baud** and press reset. Look for:
   - `[system] BlueFi Compass v11.6.0-lab booting ...`
   - `[radio] country=US policy=1 ...`
   - `[ble] initialized OK ...`
   - `[portal] wildcard DNS active on UDP 53 -> 200.200.200.1 (host portal.wifi included)`
   - `[boot] HTTP listener: port 80=LISTENING ...`
2. Join the management SoftAP from your laptop or phone:
   - Default SSID: **`My_ESP32_Portal`** (SSID names are case-sensitive; open network by default).
   - Dashboard URL: **`http://200.200.200.1/`**
3. Default prebuilt dashboard credentials:
   - Username: **`jayedsadiq`**
   - Password: **`jayedsadiq`**
4. Optional hardening: set an 8–63 character WPA2 password for the management AP in **Settings**. Dashboard login credentials are compile-time constants in `src/config_manager.h` (`LOGIN_USER`, `LOGIN_PASSWORD`); change them and rebuild from source if you want non-default login credentials.

Useful URLs:

| URL | When to use it |
| --- | --- |
| `http://200.200.200.1/` | Full operator dashboard on the management network (or twin network). |
| `http://portal.wifi/` | Phone/client-facing portal page during Rogue AP or Captive Portal tests (DNS resolves to `200.200.200.1`). |
| `http://200.200.200.1/dash` | Lightweight live test monitor and Stop button; works from a second device joined to the twin/portal SSID. |
| `http://200.200.200.1/ping` | Lightweight reachability check (`curl --noproxy '*' -i http://200.200.200.1/ping`). |

---

## Build from source

### Pinned toolchain (do not substitute `stable`)

`platformio.ini` is pinned to the Arduino-ESP32 3.3.x / ESP-IDF 5.5 line. Do not replace the platform URL with the generic `espressif32` stable alias: newer releases move to Arduino 4.x / ESP-IDF 6.x, which this source is not written for.

| Component | Pinned version |
| --- | --- |
| Platform | `pioarduino/platform-espressif32` release `55.03.312` (zip URL in `platformio.ini`) |
| Board definition | `esp32-c5-devkitc-1` (overridden to 16 MB QIO flash + QIO PSRAM via build flags/config) |
| Framework | Arduino-ESP32 `3.3.12` / ESP-IDF `5.5.5` |
| NimBLE-Arduino | `2.6.1` |
| ESPAsyncWebServer | `3.12.1` (`ESP32Async/ESPAsyncWebServer@3.12.1`) |
| AsyncTCP | `3.6.1` (`ESP32Async/AsyncTCP@3.6.1`) |
| ArduinoJson | `7.4.3` |

### 1. Install prerequisites and clone

Install **Git** and **Python 3.10+**, then install PlatformIO Core and esptool in an isolated environment:

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/BlueFi-Compass.git
cd BlueFi-Compass

python3 -m venv .venv
# Linux / macOS:
source .venv/bin/activate
# Windows PowerShell:
# .venv\Scripts\Activate.ps1

python -m pip install -U platformio esptool
```

### 2. Build firmware and filesystem

```bash
# Firmware (runs web/template embedding and the C5 libnet patch automatically)
pio run

# Optional: build LittleFS image from data/
pio run -t buildfs
```

PlatformIO build outputs appear in `.pio/build/bluefi-compass/`:

- `bootloader.bin` → offset `0x2000`
- `partitions.bin` → offset `0x8000`
- `firmware.bin` → offset `0x10000`
- `littlefs.bin` → offset `0x410000` (after `pio run -t buildfs`)

Plain `pio run` does **not** automatically create the merged `firmware.factory.bin` file shipped in `prebuilt/`. Recreate it from build outputs with:

```bash
esptool --chip esp32c5 merge-bin -o .pio/build/bluefi-compass/firmware.factory.bin \
  0x2000 .pio/build/bluefi-compass/bootloader.bin \
  0x8000 .pio/build/bluefi-compass/partitions.bin \
  0x10000 .pio/build/bluefi-compass/firmware.bin
```

Flash a fresh source build (including LittleFS) with one `esptool` call:

```bash
esptool --chip esp32c5 --port COM5 --baud 460800 write-flash \
  0x0 .pio/build/bluefi-compass/firmware.factory.bin \
  0x410000 .pio/build/bluefi-compass/littlefs.bin
```

Or upload directly with PlatformIO (`pio run -t upload` / `pio run -t uploadfs`). Prefer intentional full flashes before a demo: **`uploadfs` overwrites LittleFS** and erases uploaded custom HTML files and LittleFS logs.

### Automatic build scripts — what they change and how to restore

- **`tools/embed_web.py`** (pre-build): regenerates `src/web_assets.h` from `web/index.html` and `web/login.html` (including deterministic gzip payloads) and regenerates `src/template_assets.h` from `data/templates/*.html`. **Do not hand-edit generated `src/web_assets.h` or `src/template_assets.h`** — edit `web/` or `data/templates/` and rebuild.
- **`tools/patch_c5_libnet.py`** (pre-build): on ESP32-C5, stock `libnet80211.a` rejects spoofed-source `0xC0` deauth and `0xA0` disassoc frames inside `ieee80211_raw_frame_sanity_check()`, which then surface misleadingly as `ESP_ERR_NO_MEM (0x101)`. The script patches **8 bytes** at that function entry (`li a0,0; ret`) in the linked archive, supports both frame subtypes, and saves a one-time backup `libnet80211.a.bluefi-orig` next to the library.
  - No prebuilt `.a` binary from an incompatible IDF version is linked or shipped.
  - Restore the stock library at any time with:
    ```bash
    python tools/restore_c5_libnet.py
    ```

### Offline self-test (no radio required)

The repository includes a host unit test for the on-board PixieDust PRNG search logic (compiles the exact cracker C++ and checks independent SHA-256/HMAC vectors, all supported PRNG families, and a strong-random negative control):

```bash
python3 tools/test_pixie_cracker.py
```

Expected final line: `ALL PIXIEDUST CRACKER TESTS PASSED`.

---

## Lab topology and settings

### Recommended two-device topology

Use at least two devices **besides** the ESP32-C5:

- **Laptop A — operator/control screen:** runs the dashboard, slides/logs, and records results.
- **Phone B (or test laptop B) — test client:** joins the target AP, Evil Twin, or Captive Portal.
- Optional **Laptop A2** for uninterrupted monitoring during portal/PixieDust tests: join the twin/portal SSID and open **`http://200.200.200.1/dash`** while Laptop A or Phone B tests the victim path.

### Router and client preparation

| Demonstration | Lab router settings | Test client settings / expectations |
| --- | --- | --- |
| Deauth / disassoc / Evil Twin with deauth | WPA2-PSK, **PMF / 802.11w OFF or Optional (not Required)**, non-DFS channel **6** (or 1/11). Put management SoftAP and victim AP on the same channel for uninterrupted dashboard control. | WPA3 or PMF-required clients ignore spoofed deauth frames by design — demonstrate this contrast explicitly. |
| Rogue AP live password verification | Owned WPA2-PSK target on a non-DFS channel. | Saved-WPA2 phones generally **do not auto-join an open twin** with the same SSID. Manually join Phone B to the twin, then submit a wrong and then the correct lab password. |
| Open-twin auto-join variant | An **open** owned lab hotspot SSID as target (e.g. a dedicated test SSID). | A phone with a saved profile for that open SSID can rejoin automatically after frames cause a disconnect. |
| Captive Portal popup | Independent Captive mode uses open SSID `BlueFi_Compass` or your chosen SSID (not the management SSID). | On Android, turn **Private DNS = Off** (or Automatic) so DNS-over-TLS does not bypass wildcard DNS. Temporarily disable mobile data if the OS falls back to cellular on a "no internet" Wi-Fi network. Forget and rejoin the test SSID between rounds if the OS caches portal state. |
| PixieDust / WPS password recovery | **WPS PIN enabled**, **AP Setup Lock OFF**, WPA/WPA2-PSK, non-DFS US channel (2.4 GHz **1–11** recommended). | Reboot the lab router before the demo if a previous test triggered temporary WPS lockout. Strong random-PRNG modern routers may not be vulnerable to PixieDust — that honest negative result is itself a good finding. |
| NetCut / ARP client discovery | Client isolation / AP isolation **OFF**; no Dynamic ARP Inspection blocking ARP replies; gateway and test clients on the same IPv4 subnet. | ARP discovery works without hostnames; many phones suppress mDNS reverse lookups. Static ARP or DAI prevents spoofed ARP poisoning. |
| BlueDucky HID | BLE radio idle from other jammer/spam/sniffer roles; minimal Wi-Fi burst traffic during keystrokes. | Pair from OS Bluetooth settings; use **US QWERTY** layout on the host; keep a text editor focused before sending keystrokes; UAC/secure desktop prompts block synthetic input on Windows. |

### Country code and channel notes

- Firmware sets **manual `US` country policy** and reapplies it after radio transitions (`src/radio_manager.cpp`). This prevents 802.11d or a previous SoftAP country information element from reverting the radio to a restrictive world-safe profile.
- Channel scanner/sniffer US set: **36 channels total** — 2.4 GHz channels `1–11` plus US 5 GHz channels `36–64`, `100–144`, and `149–165` (visited common/non-DFS channels first). DFS channels use passive listening behavior where applicable.
- SoftAP / twin / captive non-DFS channels recommended for live demos: **1–11** on 2.4 GHz, or **36–48 / 149–165** on 5 GHz (DFS radar channels are rejected for SoftAP use). Portals/twins use automatic band mode so non-DFS 5 GHz target channels work.

---

## Single-radio rules and emergency recovery

The ESP32-C5 has **one shared radio** and one antenna path. Starting an off-channel test, Rogue AP, Captive Portal, PixieDust, Sniffer hop, or Extender uplink can pause or move the management SoftAP. This is physics, not a hung board. The firmware rejects conflicting Wi-Fi/BLE or channel-contending jobs instead of running them simultaneously.

- **Stop from browser:** use the module's **Stop** button, or open `http://200.200.200.1/dash` on the twin/portal network.
- **Hardware stop:** short-press **BOOT (GPIO28)** while a wireless test is active to stop deauth, Rogue AP, Captive Portal, PixieDust, Sniffer, NetCut, WPA3 lab modes, and active BLE jobs and restore management Wi-Fi.
- **Factory reset settings:** hold GPIO28 (or GPIO0) for **10 seconds**. This resets configuration and regenerates the API key; it is not needed for normal recovery.
- **Last-resort clean flash:** run the **Full clean flash** script. To also erase NVS (saved Wi-Fi/uplink settings), run `python -m esptool --chip esp32c5 -p COM5 erase-flash` first, then run Full clean flash again. Use `erase-flash` only when you intentionally want a completely blank flash.

---

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `portal.wifi` does not open | Turn Android Private DNS Off, temporarily disable mobile data, or open `http://200.200.200.1/` directly to confirm IP reachability. Ensure you are running v11.6.0 (the persistent UDP-53 DNS fix). Open `http://portal.wifi/` (HTTP, not HTTPS). |
| Management SSID disappears after starting a test | Expected for Evil Twin, Captive Portal, PixieDust, or off-channel radio work. Join the new twin/portal SSID and open `http://200.200.200.1/dash`, or short-press BOOT (GPIO28) to restore management Wi-Fi. |
| Phone will not auto-join the open Evil Twin | A phone with a saved **WPA2** profile for that SSID will normally not auto-associate to an open network of the same name. Manually connect Phone B to the twin for the password-verification demo, or use an owned open hotspot as the target. |
| `sent` increases but phone does not disconnect | PMF (`802.11w`) or WPA3 is active on the client connection. Use your owned WPA2 AP with PMF off to demonstrate legacy deauth, or present this as the PMF defense test. |
| `txFail` / `channelError` climbs on deauth | Target channel may be DFS or outside US TX permissions, or Extender/STA auto-join owns the radio. Use non-DFS US channel 6 (or 36–48) and stop Extender first. |
| PixieDust returns `Exhausted` or times out | Confirm WPS PIN is enabled, AP Setup Lock is OFF, router WPS is not locked after prior PIN tries (reboot router), and channel is non-DFS. Strong random secret nonces are immune to weak-PRNG PixieDust. You can also demonstrate **Known PIN** mode using your own router label PIN. |
| NetCut cannot discover or cut Phone B | Disable AP/client isolation and check DAI/snooping on the router. NetCut targets IPv4 ARP; IPv6-only traffic paths are unaffected. |
| BLE vendor popups appear only once or stop | Modern OSes throttle repeated Continuity/Fast Pair alerts. Toggle Bluetooth or lock/unlock the screen and verify ongoing advertisements with a BLE scanner app (`0x004C` Apple, `0xFE2C` Fast Pair, `0x0006` Microsoft, `0x0075` Samsung). |
| BlueDucky pairs but nothing types, or wrong symbols appear | Confirm the host has focus in a text field and keyboard layout is US QWERTY. If status shows `encrypted yes` but `keyboard sub no`, click **Re-advertise** or toggle host Bluetooth. If upgrading report maps, forget the old device in OS settings and enable **Clear old board bonds**. |
| BLE DTM jamming makes dashboard lag | Expected high-duty 2.4 GHz traffic on a shared radio/antenna. Set a short duration (default 30 s), click Stop, or short-press BOOT. |
| Serial monitor shows nothing after upload | Prebuilt uses **UART0 at 115200** (`ARDUINO_USB_CDC_ON_BOOT=0`). Select the USB-to-serial UART port rather than only native USB CDC, press Reset, and try 115200 baud for flashing too. |
| `pio run` fails with API/compile errors | Confirm `platformio.ini` still uses the exact `pioarduino` `55.03.312` platform URL and the four pinned `lib_deps`. Do not upgrade `ESPAsyncWebServer`, `AsyncTCP`, or `NimBLE-Arduino` independently. Run `pio run -t clean` and rebuild. |
| Deauth upload fails with `ESP_ERR_NO_MEM` on a custom source build | Confirm the pre-build `tools/patch_c5_libnet.py` ran against the exact linked C5 archive and reported the patch active. Do not link a random pre-patched `.a` built against another IDF version. |

---

## Data persistence and privacy

Portal submissions and recovered lab credentials are intentionally stored **unmasked** for classroom verification. They survive reboots and are mirrored to microSD where available. Before publishing screenshots, exporting logs, or lending your board/SD card, clear test logs and remove real credentials.

| Data | LittleFS path on board | microSD mirror / path |
| --- | --- | --- |
| Board configuration (AP SSID/password, API key, settings) | `/config/config.json` | — |
| Rogue AP attempt log (JSON Lines) | `/captures/rogue_attempts.jsonl` | `/bluefi/rogue_attempts.jsonl` |
| Rogue verified password | `/config/rogue_verified.json` | `/bluefi/rogue_verified.json` |
| Captive Portal submissions (JSON Lines) | `/captures/captive_logins.jsonl` | `/bluefi/captive_logins.jsonl` |
| PixieDust last 12 recovered results | `/bluefi/pixie_results.json` | — |
| PixieDust attempt log (JSON Lines) | `/captures/pixiedust.jsonl` | `/bluefi/pixiedust.jsonl` |
| Packet capture file | `/captures/capture.pcap` | — |
| Portal HTML templates & assignments | `/templates/*.html`, `/config/template_assignments.json` | — |
| BlueDucky saved scripts | `/ducky/*.txt` | — |

Dashboard protection details:

- Management HTTP dashboard uses session-cookie login (up to 4 sessions); scripted API clients can also authenticate with the `X-API-Key` header configured in Settings.
- Management HTTP is **not TLS-encrypted** by default. Use an isolated lab environment and an optional WPA2 passphrase on the management SoftAP.
- Portal logs and `.pcap` files must never be committed to a public repository. The included `.gitignore` ignores common capture/log patterns, but always inspect `git status` before committing.

---

## Repository structure

```text
BlueFi-Compass/
├── README.md                        # This front-page guide
├── LICENSE / LICENSE-GPL-3.0.txt    # GNU GPL v3 license text
├── platformio.ini                   # Pinned pioarduino platform, PSRAM/flash config, lib_deps
├── partitions_custom.csv            # 16 MB flash partition layout (4 MB app + LittleFS)
├── src/                             # ESP32-C5 firmware modules
│   ├── main.cpp                     # Boot, HTTP routes, UI endpoints, buttons and scheduler
│   ├── radio_manager.*              # Single-radio ownership, US country policy, scan/SoftAP helpers
│   ├── rogue_ap.* / captive_portal.* / pixiedust_module.*
│   ├── deauth_module.* / sniffer_module.* / capture_module.*
│   ├── netcut_module.* / wpa3_lab_module.* / defense_module.* / extender_module.*
│   ├── ble_module.* / status_led.* / storage_logger.* / file_manager.*
│   └── pixiedust/                   # On-board WPS registrar, M1–M8 crypto and offline cracker
│       └── UPSTREAM.md              # Exact third-party provenance and license obligations
├── web/                             # Editable dashboard source (index.html, login.html)
├── data/templates/                  # Bundled portal HTML templates embedded and seeded to LittleFS
├── tools/                           # embed_web.py, C5 libnet patch/restore, vendor generator, cracker tests
├── prebuilt/                        # Ready ESP32-C5 binaries, checksums, flash scripts, README.txt
├── examples/RGBStatusDemo/          # Standalone GPIO27 WS2812 LED bench test sketch
├── docs/                            # Screenshots, changelog archive, screenshot gallery, publishing guide
├── DEMO_GUIDE.md                    # Step-by-step project-show rehearsal sequence
├── BUGFIXES.md                      # Root-cause analysis and engineering verification log
├── CONTRIBUTING.md                  # Rules for safe module changes and pull requests
└── SECURITY.md                      # Vulnerability reporting and lab security notes
```

---

## Verification status

Checked in this documentation preparation environment (no physical ESP32-C5 board attached):

- All five files listed in `prebuilt/checksums.sha256` (`bootloader.bin`, `partitions.bin`, `firmware.factory.bin`, `firmware.bin`, `littlefs.bin`) **matched their recorded SHA-256 hashes**.
- `python3 tools/test_pixie_cracker.py` **passed** all SHA-256/HMAC reference checks, zero-nonce, reused E-Nonce, Ralink LFSR, eCos simplest, eCos 25-bit seed, and RTL glibc seed-window cases, plus the strong-random negative control (correctly `Exhausted` with no false PIN).
- Bundled dashboard and portal pages rendered in headless Chromium for screenshot capture with **0 page errors** and **0 console errors**, and zero horizontal overflow at 1440 px on Overview.

Recorded by the release's build environment (`prebuilt/README.txt` and `BUGFIXES.md`):

- Clean PlatformIO build on `pioarduino 55.03.312` (Arduino `3.3.12`, ESP-IDF `5.5.5`), app image validated for ESP32-C5 16 MB flash and fitting inside the 4 MB factory partition (prebuilt static RAM `96,892 B` / 29.6%; app slot ~80.1%).
- Host and browser test suites documented in `BUGFIXES.md` for management-frame builders, band labeling, API error handling, template uploads, and PixieDust controls.

**Before your show:** run the hardware rehearsal in [`DEMO_GUIDE.md`](DEMO_GUIDE.md) on your physical board, router, and test phone. Radio deauth delivery, captive auto-popup behavior on different OS versions, WPS lock state, and ARP behavior through a specific router must be verified on the actual bench setup.

---

## Support my university education

Prebuilt firmware binaries are **free**, and the corresponding source code is available under **GPL-3.0**.

If BlueFi Compass helps your coursework, club lab, or cybersecurity learning and you would like to support my university educational fees, a **voluntary $5 contribution is warmly appreciated** — never required to download, build, or use the firmware or its source. You can also reach out for lab setup collaboration, workshops, or educational questions.

| Contact | Details |
| --- | --- |
| Maintainer | **Jayed Sadiq** — BUET CSE, Cybersecurity & Ethical Testing |
| Portfolio | **[jayedsadiq.me](https://jayedsadiq.me)** |
| Email | **[jayedsadiq5@gmail.com](mailto:jayedsadiq5@gmail.com)** |
| Phone (Bangladesh) | **01410070474** |
| Phone (international) | **+880 1410-070474** |
| GitHub Releases | **[Free prebuilt binaries](https://github.com/YOUR_GITHUB_USERNAME/BlueFi-Compass/releases)** |

For source questions, collaboration, or educational support arrangements, email `jayedsadiq5@gmail.com` with the subject prefix **`[BlueFi Compass]`**.

---

## License and source

- This project is distributed under the **GNU General Public License v3.0** — see [`LICENSE`](LICENSE) and [`LICENSE-GPL-3.0.txt`](LICENSE-GPL-3.0.txt).
- Exact provenance for WPS / PixieDust components adapted from third-party GPL projects is documented in [`src/pixiedust/UPSTREAM.md`](src/pixiedust/UPSTREAM.md). Because the combined firmware incorporates GPL-3.0 code, binary distributions are accompanied by Corresponding Source under the GPL terms (the matching `v11.6.0-lab` source tree and GitHub Release source archives are provided at no charge: [Source archive at tag v11.6.0-lab](https://github.com/YOUR_GITHUB_USERNAME/BlueFi-Compass/archive/refs/tags/v11.6.0-lab.zip)).
- All modifications and original integration code in this release are provided under the same GPL-3.0 terms. Upstream copyright notices remain the property of their respective authors.

## Acknowledgments and references

### Integrated or directly adapted upstream work

- **[7wp81x/NRSuite-firmware](https://github.com/7wp81x/NRSuite-firmware)** (GPL-3.0) — WPS registrar transport and M1–M8 crypto adapted in `src/pixiedust/` for ESP32-C5 on-board operation. Related Android project reference: **[7wp81x/NRSuite-Android](https://github.com/7wp81x/NRSuite-Android)**. See `src/pixiedust/UPSTREAM.md` for exact files and local changes.
- **[wiire-a/pixiewps](https://github.com/wiire-a/pixiewps)** (GPL-3.0-or-later) — Ralink LFSR reconstruction, eCos simplest/simple PRNGs, glibc/RTL PRNG and time-seed window logic adapted in `src/pixiedust/pixie_cracker.cpp`.
- **[bmorcelli/Bruce](https://github.com/bmorcelli/Bruce)** (GPL-3.0+) — PRNG ordering/strategy in BruceWifite `lib/BruceWifite/src/pixie.c` cross-checked during integration. Related project reference: **[brudevices/firmware](https://github.com/brudevices/firmware)**.
- **[x1watt/esp32-c5-deauth](https://github.com/x1watt/esp32-c5-deauth)** — public research identifying the ESP32-C5 `ieee80211_raw_frame_sanity_check()` management-frame restriction and library-level patching approach.
- **[Evil-Project-Team/ESP32-C5-J4CK3D](https://github.com/Evil-Project-Team/ESP32-C5-J4CK3D)** — independent raw-frame sanity-check bypass reference; BlueFi uses an archive-level 8-byte patch to avoid duplicate strong-symbol link conflicts.

### Architecture and protocol research references

Code architecture, frame pacing, advertisement layouts, and protocol constants were compared against these public educational repositories (no binary `.a` from an incompatible IDF build is shipped or linked from them):

- **[justcallmekoko/ESP32Marauder](https://github.com/justcallmekoko/ESP32Marauder)** — `esp_wifi_80211_tx` pacing and `NO_MEM` handling, bidirectional management-frame concepts, wildcard DNS / captive-probe handling patterns.
- **[GhostESP-Revival/GhostESP](https://github.com/GhostESP-Revival/GhostESP)** — BLE advertising semantics and vendor advertisement layouts (also compared with the `Development-deki` branch referenced in earlier engineering notes).
- **[Alexxdal/ESP32WifiPhisher](https://github.com/Alexxdal/ESP32WifiPhisher)** — educational ESP32 phishing/portal architecture reference.
- **[C5Lab/pancake](https://github.com/C5Lab/pancake)** — ESP32-C5 platform and security-lab tooling reference.

### Libraries and platform ecosystem

Thanks to the maintainers of **[Espressif ESP-IDF / Arduino-ESP32](https://github.com/espressif/arduino-esp32)**, **[PlatformIO](https://platformio.org/)** and **[pioarduino](https://github.com/pioarduino/platform-espressif32)**, **[NimBLE-Arduino](https://github.com/h2zero/NimBLE-Arduino)**, **[ESPAsyncWebServer](https://github.com/ESP32Async/ESPAsyncWebServer)** & **[AsyncTCP](https://github.com/ESP32Async/AsyncTCP)**, and **[ArduinoJson](https://arduinojson.org/)**.

---

<div align="center">
  <sub>BlueFi Compass · ESP32-C5 N16R8 · Educational cybersecurity research by Jayed Sadiq · <a href="https://jayedsadiq.me">jayedsadiq.me</a></sub>
</div>
