BlueFi Compass v11.6.0-lab — ESP32-C5 N16R8 prebuilt images
==========================================================

Built from this exact source tree (UI refresh build; BLE controller/host init + BlueDucky fix retained) with PlatformIO
(pioarduino platform-espressif32 55.03.312, Arduino 3.3.12 / ESP-IDF 5.5.5, NimBLE-Arduino 2.6.1). The C5 libnet80211 raw-frame
sanity-check patch is active (deauth/disassoc raw TX enabled). Wi-Fi country = US (manual policy).


Overview dashboard update in this prebuilt refresh (v11.6.0-lab source tree):
- Overview only: removes game/template mock cards, reviews, timeline, hours and letter shortcuts; replaces them with
  RF/security KPIs, board resource KPIs, lab toolkit shortcuts, live Strongest networks and RF band profile.
- Topbar/right rail: System status, Live monitoring and Terminal logs labels; illustrated operator avatar + vector tool icons.
- Live metrics: new read-only GET /api/overview supplies lightweight heap/PSRAM/LittleFS/client/RSSI and summary fields.
  Overview also cross-checks LittleFS via /api/files and Bluetooth devices via /api/ble/status, so values do not stall at 0
  when the large aggregate /api/status response is busy. /api/status and all other module endpoints are unchanged.
- App-only flash (flash_app_only scripts / 0x10000 firmware.bin) updates the embedded dashboard without erasing settings/logs.
- Latest Overview pass: removes the duplicate "Lab toolkit" card block from Overview only (sidebar/bottom-nav tools unchanged), uses the operator photo as a 128x128 Base64 JPEG avatar, refreshes the warm coral-plum bento styling and adds a live RF band donut. Also fixes mobile hero/label clipping, tablet grid gaps, radar band colors/legend spacing and Overview chart sampling.

Files and offsets (16 MB flash, partition table in partitions.bin):
- firmware.factory.bin : merged factory image at 0x0 (bootloader 0x2000, partitions 0x8000, app 0x10000; 3,547,968 bytes; refreshed Overview + photo avatar)
- firmware.bin         : app-only image at 0x10000 (3,482,432 bytes; keeps LittleFS files, settings and saved passwords; refreshed Overview + photo avatar)
- bootloader.bin       : 0x2000 (unchanged from v11.5.0-lab)
- partitions.bin       : 0x8000 (unchanged from v11.5.0-lab)
- littlefs.bin         : LittleFS filesystem at 0x410000 (12,517,376 bytes = 0xBF0000; contains updated templates)

PlatformIO memory summary: RAM 96,892 B (29.6% of 327,680 B static), Flash 3,357,873 B (80.1% of 4 MB app slot).
esptool image-info on firmware.bin: ESP32-C5, 16 MB flash, 80 MHz DIO, checksum 0x77 valid, validation hash valid.

BLE / BlueDucky fix in this build (v11.6.0-lab BLE update):
- BLE controller + NimBLE host now initialize synchronously at boot in setup() BEFORE Wi-Fi, SoftAP,
  lwIP, HTTP routes and module workers fragment internal SRAM (no more lazy "intBlk 14KB / st 0->0"
  failure). Once synced, BLE radio stays idle until a BLE tool is started; modes remain mutually exclusive.
- General malloc()/new() buffers >64 B prefer the 8 MB PSRAM from the first line of setup(), keeping
  internal DMA RAM free for Wi-Fi and BLE pools. Explicit INTERNAL/DMA heap calls (Wi-Fi buffers,
  FreeRTOS stacks, BLE pools) are unaffected.
- Lazy ensureReady() remains as fallback with an 8 KB transient init task stack, clean controller
  rollback on failure, DMA-aware diagnostics (dmaBlk / failed alloc size+caps), and a 30 s timeout message.
- BLE scan uses controller/host duplicate filtering per 240 ms burst to avoid onResult String churn.
- BlueDucky: faster security re-initiation retry (1.8 s), DuckyScript STRING / STRINGLN preserve trailing
  spaces and match whole command words, REM only matches whole comment keyword. HID GATT keyboard (ID 1)
  + mouse (ID 2) report map, pair-first persistent manager, bonding + Just Works SC unchanged.
- Expected healthy boot lines on UART0 (115200):
    [ble] ctrl/host init start: ... freeInt=... intBlk=... dmaFree=... dmaBlk=...
    [ble] initialized OK: freeInt ... KB -> ... KB, intBlk ... KB, dmaFree ... KB, dmaBlk ... KB
    [mem] after early BLE init          freeHeap=... largestIntBlock=... freeDma=... largestDma=...

Flash choices (all scripts auto-apply --chip esp32c5 --baud 460800):
  1. Recommended normal update (keeps settings, custom HTML files and logs):
       Linux/macOS: sh prebuilt/flash_app_only.sh /dev/ttyUSB0
       Windows:     prebuilt\flash_app_only.bat COM5
       Direct: python -m esptool --chip esp32c5 --port COM5 --baud 460800 write-flash 0x10000 prebuilt/firmware.bin
     App-only update recommended for this UI refresh (also retains the BLE fix; LittleFS and partitions unchanged).
     It updates the embedded dashboard and login pages while preserving settings, files and logs.
     After an app-only update on a board that previously ran an older build, /templates/router_issues.html on
     flash is only seeded when missing. To get the latest default student-optional template and cleanest state,
     either use full clean flash below OR re-upload data/templates/router_issues.html via Files -> Upload HTML.
  2. Full clean factory + LittleFS (best for a clean pre-show board):
       sh prebuilt/flash_full_clean.sh /dev/ttyUSB0     Windows: prebuilt\flash_full_clean.bat COM5
     Overwrites LittleFS (custom scripts/templates on LittleFS replaced by bundled pack). microSD files untouched.
  3. Factory image only (0x0, preserves existing LittleFS): flash_factory.sh / flash_factory.bat

Verify downloads first: cd prebuilt && sha256sum -c checksums.sha256

Logs & saved credentials (survive reboot):
- Rogue verified password: LittleFS /config/rogue_verified.json + SD /bluefi/rogue_verified.json (mirrored).
- Rogue attempts JSONL: SD /bluefi/rogue_attempts.jsonl and LittleFS /captures/rogue_attempts.jsonl (password unmasked).
- Captive submissions JSONL: SD /bluefi/captive_logins.jsonl and LittleFS /captures/captive_logins.jsonl.
- PixieDust results: LittleFS /bluefi/pixie_results.json; attempt log: SD /bluefi/pixiedust.jsonl and LittleFS /captures/pixiedust.jsonl.
- HTML template assignments: LittleFS /config/template_assignments.json.
- Default SD SPI pins: CS=GPIO6, SCK=GPIO10, MISO=GPIO9, MOSI=GPIO8. LittleFS mirrors keep logs even without an SD card.

Serial monitor: UART0 at 115200 baud. Boot line starts:
  [system] BlueFi Compass v11.6.0-lab booting
Management dashboard: My_ESP32_Portal, http://200.200.200.1/ (default login jayedsadiq / jayedsadiq).
During Rogue / Captive: join the twin or portal SSID and open http://portal.wifi/ (test page) or http://200.200.200.1/dash (operator control).
Short-press BOOT (GPIO28): stops active wireless test and restores management Wi-Fi. Hold 10 s = factory reset.
