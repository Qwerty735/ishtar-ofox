# OrangeFox Recovery R12.0 (Android 16) — Xiaomi 13 Ultra (`ishtar`)

[![Build OrangeFox R12.0 (A16) - ishtar](https://github.com/Qwerty735/ishtar-ofox/actions/workflows/build-ofox.yml/badge.svg?branch=main)](https://github.com/Qwerty735/ishtar-ofox/actions/workflows/build-ofox.yml)

Unofficial [OrangeFox Recovery](https://orangefox.download/) device tree for the **Xiaomi 13 Ultra** (`ishtar`, Qualcomm Snapdragon 8 Gen 2 / SM8550, platform `kalama`), based on Android 16 (`fox_16.0` / R12.0).

- **Device:** Xiaomi 13 Ultra (`ishtar`)
- **Maintainer:** [Qwerty735](https://github.com/Qwerty735)
- **OrangeFox base:** R12.0, `fox_16.0` manifest
- **Device family:** `sm8550` (shared tree with `fuxi`, `nuwa`, `socrates`, `vermeer`; the build product is `twrp_ishtar`)
- **Base device tree:** [`Qwerty735/android_device_xiaomi_sm8550_TWRP`](https://github.com/Qwerty735/android_device_xiaomi_sm8550_TWRP) (`twrp-16`), with OrangeFox `fox_16.0` adaptations

## Downloads

Builds are produced automatically by GitHub Actions on every push to `main` and can be triggered manually from the [Actions tab](https://github.com/Qwerty735/ishtar-ofox/actions/workflows/build-ofox.yml). Each successful run publishes a prerelease under [Releases](../../releases):

| File | Description |
| --- | --- |
| `OrangeFox-R12.0_A16-Unofficial-ishtar.zip` | OrangeFox installer zip (flash from an existing custom recovery) |
| `OrangeFox-R12.0_A16-Unofficial-ishtar.img` | Recovery image for fastboot (kernel is not embedded; uses the kernel from your current ROM) |
| `SHA256SUMS.txt` | SHA-256 checksums for the files above |

Run artifacts (image, zip, checksums and on failure logs) are also attached to each workflow run for 14 days.

## Features

- OrangeFox R12.0 UI on the Android 16 (`fox_16.0`) recovery base
- A/B device with a dedicated `recovery` partition (`BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true`, header v4)
- AVB 2.0 / vbmeta handling via `magiskboot` (OrangeFox default)
- Forced encryption / FBE with metadata decryption (`TW_INCLUDE_CRYPTO`, `TW_INCLUDE_FBE_METADATA_DECRYPT`, fscrypt policy 2)
- Decryption on Android 16 ROMs (`PLATFORM_VERSION := 16`)
- Fastbootd, ADB sideload, MTP, USB OTG, NTFS via `ntfs-3g`
- Bash shell, full `tar`, `zip`, `sed`, `xz`, `nano` and busybox `ps` built in
- Repack tools, resetprop, lpdump, lptools
- Haptic feedback via the AIDL vibrator HAL (`IVibrator/vibratorfeature`) and Xiaomi touch permission fix
- Custom CPU temperature path, 60 Hz framerate, portrait HDpi theme
- OrangeFox `fox_16.0` specifics:
  - `magisk_prebuilt` and `customzip` (Magisk addon) removed; `FOX_DELETE_MAGISK_ADDON=1`
  - `magiskboot` dropped from `/proc/sys/walt/sched_lib_name`
  - `android.system.keystore2` added to `PRODUCT_PACKAGES`
  - `OF_SUPPORT_ALL_BLOCK_OTA_UPDATES` / `OF_FIX_OTA_UPDATE_MANUAL_FLASH_ERROR` not enabled (incompatible with the virtual A/B vanilla build inherited from `virtual_ab_ota.mk`)
  - Obsolete `FOX_USE_NANO_EDITOR` flag removed (nano is built from source by default)

## Repository layout

```
.
├── .github/workflows/build-ofox.yml   # CI: sync fox_16.0, build twrp_ishtar, publish release
├── manifests/ishtar.xml               # local manifest dependency (hardware/qcom-caf/bootctrl)
├── Android.bp / Android.mk            # soong_namespace, subdir includes
├── AndroidProducts.mk                 # product makefiles for the sm8550 family
├── BoardConfig.mk                     # board/platform configuration
├── device.mk                          # common product configuration
├── twrp_ishtar.mk                     # product definition for ishtar (PRODUCT_DEVICE := fuxi)
├── vendorsetup.sh                     # OrangeFox build variables (OF_MAINTAINER=Qwerty735, ...)
├── init/                              # libinit_fuxi
├── bootctrl/                          # bootctrl.xiaomi_sm8550, android.hardware.boot@1.2-impl-qti
├── gpt-utils/                         # libgptutils.xiaomi_sm8550
├── prebuilt/                          # per-device vendor blobs, kernel modules and modules.blocklist
├── recovery/root/                     # recovery ramdisk overlay (init rc, fstab, flags, firmware blobs)
└── security/                          # MIUI release key (otacert)
```

> **Note:** `PRODUCT_DEVICE := fuxi` in `twrp_ishtar.mk`, so the tree must be placed at `device/xiaomi/fuxi` even when building `twrp_ishtar`.

## Building

### Local manifest dependency

The OrangeFox `fox_16.0` manifest is a complete AOSP-based manifest but does **not** include the Qualcomm CAF bootctrl HAL. The device tree's Soong namespace imports `hardware/qcom-caf/bootctrl` and builds `bootctrl.xiaomi_sm8550.recovery` and `android.hardware.boot@1.2-impl-qti.recovery` against it, so `manifests/ishtar.xml` adds:

```xml
<project path="hardware/qcom-caf/bootctrl"
         name="LineageOS/android_hardware_qcom_bootctrl"
         remote="github"
         revision="lineage-23.2-caf" />
```

### Local build (Linux, ~100+ GB disk, 16 GB RAM + swap recommended)

```bash
mkdir -p ~/ofox && cd ~/ofox
repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
mkdir -p .repo/local_manifests
cp /path/to/ishtar-ofox/manifests/ishtar.xml .repo/local_manifests/ishtar.xml
repo sync -c -j6 --no-clone-bundle --no-tags

mkdir -p device/xiaomi/fuxi
rsync -a --delete --exclude '.git' --exclude '.github' /path/to/ishtar-ofox/ device/xiaomi/fuxi/

source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
export FOX_BUILD_DEVICE=ishtar
export FOX_BUILD_TYPE=Unofficial
lunch twrp_ishtar-bp2a-eng
mka adbd recoveryimage -j$(nproc --all)
```

Outputs are written next to the product output (`out/target/product/fuxi/OrangeFox-R12.0_A16-Unofficial-ishtar.img` and `.zip`); depending on how `OUT_DIR` is resolved they may end up under a nested `out/target/product/fuxi/target/product/fuxi/` path.

Build environment: the OrangeFox [`setup/android_build_env.sh`](https://gitlab.com/OrangeFox/misc/scripts) script installs the required packages and GNU make 4.3 (plus `rsync` and `aria2`).

### CI build

[`.github/workflows/build-ofox.yml`](.github/workflows/build-ofox.yml) runs on `ubuntu-latest`:

1. Checks out this repo and frees disk space.
2. Installs the OrangeFox build environment (`android_build_env.sh`, `rsync`, `aria2`).
3. `repo init`/`repo sync` of `fox_16.0` with `manifests/ishtar.xml` copied into `.repo/local_manifests/` (5 retries, log saved to `sync.log`).
4. Deletes `.repo/project-objects/*.git` except `bootable/recovery` (kept for the banner branch/commit), then names the local `bootable/recovery` branch `fox_16.0`.
5. Copies this tree to `device/xiaomi/fuxi`.
6. Creates an adaptive swapfile (free disk − 30 GB, capped at 40 GB) and enables zram/zswap where available.
7. Runs `lunch twrp_ishtar-bp2a-eng` and `mka adbd recoveryimage`, inside a memory-limited cgroup with the runner protected from the OOM killer; a RAM/swap/disk monitor is logged to `resource-monitor.log` and the build output to `build.log`.
8. Collects `OrangeFox-*.img`, `OrangeFox-*.zip` and `SHA256SUMS.txt`, uploads them as workflow artifacts, and on success creates a GitHub release tagged `OFRP-R12.0-YYYYMMDD-HHMM` (prerelease).

## Installing

Always make a backup and read the [OrangeFox installation wiki](https://wiki.orangefox.tech/en/guides) first.

- **From an existing custom recovery (TWRP / OrangeFox):** flash `OrangeFox-R12.0_A16-Unofficial-ishtar.zip`.
- **From fastboot (A/B device):**

  ```bash
  fastboot flash recovery OrangeFox-R12.0_A16-Unofficial-ishtar.img
  # or flash a specific slot explicitly
  fastboot flash recovery_a OrangeFox-R12.0_A16-Unofficial-ishtar.img
  fastboot flash recovery_b OrangeFox-R12.0_A16-Unofficial-ishtar.img
  fastboot reboot recovery
  ```

- The image does not contain a kernel; it boots with the kernel from your current ROM (HyperOS or a GKI custom ROM).
- Verify downloads with `sha256sum -c SHA256SUMS.txt`.

## Notes

- These are **unofficial** builds. Please do not report issues to the OrangeFox team; report them in this repository's [Issues](../../issues) with logs and the exact release/run used.
- Builds are test builds unless a release note says otherwise; recovery is new for Android 16 on `ishtar` and may need fixes from real-device testing (boot, touch, decryption, vibration, MTP, OTG, backup/restore, etc.).

## Credits

- [OrangeFox Recovery Project](https://gitlab.com/OrangeFox) for OrangeFox R12.0 and the `fox_16.0` manifest/build scripts
- [TeamWin Recovery Project](https://twrp.me/) for TWRP
- [Qwerty735](https://github.com/Qwerty735) for the `sm8550` / `ishtar` device tree
- [TheMysticle](https://github.com/TheMysticle) for the `ofox-16` OrangeFox adaptations used as a reference
- [LineageOS](https://github.com/LineageOS/android_hardware_qcom_bootctrl) for the CAF bootctrl HAL

## License

The device tree is distributed under the Apache License 2.0 (see file headers); OrangeFox-specific scripts and patches follow their respective GPL-3.0-or-later licenses.
