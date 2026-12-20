## Task 1.2: Board Documentation & Configuration

- **Target board / SoC:** Raspberry Pi 4 Model B (Broadcom BCM2711)
- **Architecture:** 64-bit (`arm64`)
- **Defconfig:** `rpi_arm64_defconfig`
- **Boot handoff:** GPU firmware (`start4.elf` / `fixup4.dat`) initializes SDRAM/hardware and loads `u-boot.bin` as the kernel, which then hands off to the Linux kernel.

## Answers to Task Questions

- **Task 1.1 (Clone trade-off):** A shallow single-branch clone (`--depth=1 --branch ...`) saves bandwidth and disk space when building a single known release, whereas a full clone preserves complete commit history and tags for `git log`, `git bisect`, or switching versions offline.
- **Task 1.6 (DTB pattern):** Follows `<soc>-rpi-<model>-<variant>.dtb` (e.g., `bcm2836-rpi-2-b.dtb` for Raspberry Pi 2 Model B).

## What I Actually Did (Step by Step)

### 1. Host Setup & Building U-Boot (`v2026.07`)
- Worked on my Ubuntu host (nikit) with the aarch64-linux-gnu cross-compiler and built out-of-tree (O=build) from /home/nikit/IOMICO/Lecture_2/u-boot.
- Exported ARCH=arm64 and CROSS_COMPILE=aarch64-linux-gnu-, then ran make O=build -j$(nproc).
- Hit a host-side build error on `tools/mkeficapsule.c` (`fatal error: gnutls/gnutls.h: No such file or directory`). Installed `libgnutls28-dev` and resumed the build so it reused the already-compiled object files.
- Copied `build/u-boot.bin` and `build/arch/arm/dts/bcm2711-rpi-4-b.dtb` into my working folder (`boot/`).

### 2. Firmware Blobs & `config.txt`
- Shallow-cloned `raspberrypi/firmware` and copied only the Pi 4 files into `boot/`:
  - `start4.elf` and `fixup4.dat` (skipped `bootcode.bin` since Pi 4's initial bootloader lives in SPI EEPROM)
  - `overlays/disable-bt.dtbo` (to free the primary PL011 UART from Bluetooth)
- Created `config.txt` with `enable_uart=1`, `kernel=u-boot.bin`, `arm_64bit=1`, and `dtoverlay=disable-bt`.

### 3. SD Card Partitioning & Flashing
- Checked `lsblk` and `dmesg` to confirm the SD card was `/dev/sda` (29.7 GiB card reader) and stayed clear of `nvme0n1`.
- Partitioned `/dev/sda` with MBR (`msdos`) + a single FAT32 partition aligned at `1MiB`, formatted it with `mkfs.vfat -F 32 /dev/sda1`, copied the boot files and `overlays/` to `/mnt/boot`, ran `sync`, and unmounted cleanly.

### 4. UART Wiring & `U-Boot>` Bring-Up
- Connected a 3.3V Prolific USB-to-TTL adapter (`GND -> Pin 6`, `RXD -> Pin 8 / GPIO 14`, `TXD -> Pin 10 / GPIO 15`) and opened `tio v2.7` on `/dev/ttyUSB0` while logging to `uboot_boot.log`.
- Powered on the Pi 4 and reached the interactive `U-Boot>` prompt:
  - **Banner:** `U-Boot 2026.07 (Dec 20 2026 - 15:08:59 +0530)` on `RPI 4 Model B (0xd03115)` with `DRAM: 7.9 GiB` and `devicetree: board`.
  - **Autoboot output:** Showed expected fallback messages with no Linux kernel/EFI image, `uboot.env`, or Ethernet cable connected (`Unable to read "uboot.env"`, `Card did not respond to voltage select! : -110`, EFI boot manager failure, and `bcmgenet: PHY startup failed: -110`).
