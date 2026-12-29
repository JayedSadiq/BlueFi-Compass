# Security Policy

BlueFi Compass is educational security-lab firmware. Security reports about flaws in BlueFi Compass itself (dashboard authentication/session handling, HTTP API access control, buffer parsing, memory corruption, unsafe HTML handling, or unintended persistence) are welcome.

## Supported versions

| Version | Supported |
| --- | --- |
| `v11.6.0-lab` (latest release) | Yes |
| Older prebuilt releases | No — please update first |

## Reporting a vulnerability

- **Preferred:** use GitHub **Security → Report a vulnerability** (Private vulnerability reporting) on this repository.
- **Email:** [jayedsadiq5@gmail.com](mailto:jayedsadiq5@gmail.com) with subject `[BlueFi Compass Security]`.

Include:

- Firmware version/tag or commit SHA, whether flashed from prebuilt or built from source.
- Board model (expected ESP32-C5 N16R8), flash size, and whether microSD was attached.
- Module or HTTP endpoint affected and minimal reproduction steps or proof-of-concept requests.
- Observed vs. expected behavior and UART0 (115200 baud) log excerpt.

Please redact real Wi-Fi passwords, student identifiers, private SSIDs, and personal data from logs and screenshots. Do not publicly disclose an exploitable vulnerability in a public Issue before the maintainer has had a reasonable opportunity to respond.

## Intentional lab behavior vs. vulnerabilities

Some behaviors are intentional for an isolated cybersecurity teaching lab and are documented in `README.md`:

- Rogue AP, Captive Portal, deauth/disassoc, WPS PixieDust, NetCut ARP tests, BLE vendor advertisements, and BlueDucky HID are built for **owned and authorized** lab targets only.
- Management dashboard HTTP is plaintext by design (no TLS stack on the embedded server); an open AP allows other associated clients on that local link to observe traffic.
- Portal submissions and recovered lab credentials are deliberately logged **unmasked** to LittleFS and mirrored to microSD so students can inspect results after reboot.
- Uploaded custom portal HTML is served to portal clients and can contain JavaScript when you choose custom pages. Only upload HTML you trust.

## Baseline hardening checklist for operators and students

1. **Dashboard login:** the default prebuilt login (`jayedsadiq` / `jayedsadiq`) is compiled into `src/config_manager.h`. For untrusted environments, change `LOGIN_USER` and `LOGIN_PASSWORD` and rebuild from source.
2. **Management AP encryption:** set an 8–63 character WPA2 passphrase for `My_ESP32_Portal` in **Settings**. Default management SoftAP is open unless configured.
3. **API key:** keep the `X-API-Key` secret. Rotate it from Settings (or reset configuration) if shared in a screenshot or script repository. Do not commit live `apiKey` values.
4. **Logs and captures:** clear Rogue/Captive/PixieDust logs from dashboard or Files after class and before handing off or lending the board/SD card. Download evidence privately if you need it for a report.
5. **Browser trust:** only assign/upload portal HTML you have reviewed. SSIDs and BLE names shown in the admin dashboard are inserted via `textContent` to reduce DOM-injection risk; custom templates you upload are your own trusted code.
6. **Flash provenance:** download prebuilt releases only from the official GitHub Releases page and verify `prebuilt/checksums.sha256` before flashing.
7. **Build integrity:** source builds run `tools/patch_c5_libnet.py` against your local PlatformIO `libnet80211.a` and keep a `.bluefi-orig` backup. Never download random pre-patched binary `.a` archives from unverified sources.
