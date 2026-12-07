# Henge iPhone stability patch — notes

This patch is based on the supplied `Henge-main-fixed.zip`.

## Included changes

1. **On-device diagnostics viewer**
   - Settings now has a Diagnostics page.
   - Displays the in-memory log, supports filtering, refresh, copying visible entries, and exporting `Documents/henge.log`.
   - The VM boot error card now has a **View diagnostics** button to open the existing session details/log view.

2. **Safer guest RAM selection**
   - `GuestMemory.prepare` now caps guest RAM to the device's suggested safe RAM amount, as well as the existing storage and largest-mapping limits.
   - The selected/requested amounts and the reason for reducing RAM are written to `henge.log`.
   - On an iPhone 12 Pro Max (6 GB physical RAM), Henge's current device heuristic suggests 3 GB guest RAM. This reduces the chance that a machine configured on a higher-memory device requests too much RAM here. It cannot guarantee a successful boot if iOS has little free memory or the JIT/mapping allocation fails.

## Not implemented / platform limits

- **Apple Account / iCloud sign-in:** the supplied upstream README itself lists Apple Account sign-in as a known limitation. This patch does not bypass Apple's identity checks, fabricate credentials, or claim to repair Apple's authentication servers. A failed sign-in must be diagnosed from the new log; the emulator's virtual hardware identity, macOS version, Apple-side verification, and network path can all matter.
- **Installing Mac apps:** Henge already has an experimental in-guest Mac-app translation feature (`Mac Apps`) for certain programs. It is not a general replacement for the Mac App Store and does not install every macOS app. iCloud/App Store installation still depends on Apple services and compatibility.
- **Background operation:** iOS controls app suspension and termination. Henge already uses a finite background task during installation/download, but an iOS app cannot guarantee that it stays alive indefinitely or prevent the user/system from closing it. Keep Henge in the foreground and the iPhone powered during large macOS restore operations. A true long-running background downloader would require a dedicated background `URLSession` implementation and a careful redesign of the existing resumable download pipeline.
- **Remote screen sharing/control:** this patch does not add an unauthenticated remote-control server. Henge currently supports local touch/keyboard/mouse input, clipboard/shared-folder integration, and compatible external displays. Full PC-to-iPhone network screen control needs a separately designed, authenticated remote-display/input service and network exposure strategy; it cannot be safely enabled by simply opening a port.
- **Network speed:** the guest uses Henge's emulated/user-mode networking. Real throughput depends on the iPhone, JIT/emulation load, Wi-Fi, DNS, and the guest OS. A UI setting cannot make the emulated network faster than those limits. The patch does not claim an artificial speed increase.

## Build / verification

The source files were edited, but this environment does not have Apple's Xcode/iOS SDK signing environment. Therefore an IPA was not built and runtime stability on the iPhone has not been verified. Build using the repository's documented Xcode 27+ workflow and test with a backed-up/exported VM first.

## Round 2 (resolution, background download, tools)
- Mac settings: the Screen section is now always shown (it was hidden on iPhones). Presets 1280x720 / 1600x900 / 1920x1080 / 2560x1440, "Fit this device", and Custom with width and height steppers. Applies at the next start of the Mac.
- Installer: `KeepAlive.swift` plays silence (audio background mode is already declared) while a macOS download/restore runs, so it continues with Henge in the background. Not guaranteed if iOS runs low on memory or the app is swiped away.
- Settings > Tools: free storage, memory available, clear temporary files (leftover ram.tmp and temp folder only), copy device details.
- Not changed: iCloud sign-in (see the reply for the log evidence).
