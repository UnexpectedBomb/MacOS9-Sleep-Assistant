# Building Sleep Assistant

Sleep Assistant is two pieces of code in one file: a 68K INIT (the startup code Mac OS runs) and a resident PowerPC
fragment (the driver that does the work), packed together with Rez into a MacBinary file.

## What you need

- A Mac running macOS, with [Retro68](https://github.com/autc04/Retro68) built for **both** targets: the PowerPC
  toolchain and the 68K one. The build script expects them under `~/Retro68-build` (`toolchain/` and
  `toolchain-m68k/`). Retro68 puts both into `toolchain/`, so give that folder its second name once:
  `ln -s toolchain ~/Retro68-build/toolchain-m68k`. The release was built with GCC 12.2.0 from Retro68's commit 83b9c8d2c5.
  Retro68 of December 2026 has GCC 16.1, which I have not tried.
- With Homebrew's Boost 1.90 that commit stops at once, because Boost has no separate `system` library any more. Take the word
  `system` out of the line `find_package(Boost COMPONENTS ...)` in the `CMakeLists.txt` of Retro68's `ConvertObj`, `PEFTools`,
  `ResourceFiles` and `Rez`.
- Apple's Universal Interfaces 3.4, put into Retro68 before it is built (Retro68's README says how). The interfaces that come
  with Retro68 lack some of the headers used here, such as `DriverServices.h`, `NameRegistry.h` and `USB.h`.
- CMake 3.13 or later.
- Python 3.

## Build

```bash
cd src
UWAKE_MODE=A ./build-usb-wake.sh
```

The result is in `src/build-A/`:

- `SleepAssistant.bin`: the MacBinary file to copy to a Mac and expand with StuffIt Expander;
- `Sleep Assistant`: the same file with its resource fork, for copying onto a disk image directly.

The script stops on the first failure. At the end it checks the package with three scripts:

- `scripts/check-package.py`: the file's name, type and creator, that the code carries the build tag of the source, and that
  it is not a development build;
- `scripts/check-vers.py`: the version that Get Info, Extensions Manager and Apple System Profiler show (`2.0`, and nothing
  else but the product line, "Sleep Assistant 2.0");
- `scripts/check-desc.py`: the description that Extensions Manager shows under "Show Item Information".

## Options

- `UWAKE_MODE=A` is the shipping design (Apple's USB stack kept running across the sleep). `UWAKE_MODE=B` builds an
  earlier experiment (Apple's PowerBook sleep mode) that is kept in the source for reference; it is not what ships. Always
  give `UWAKE_MODE=A`: without it the script builds B, under the same file name in `src/build-B/`.
- `UWAKE_PAINT=1` builds a development variant into `build-A-dev/` that paints a row of status squares at the
  bottom-left of the screen. It is for troubleshooting only; never install it for everyday use.
- `UWAKE_QTEST=1` with `BD=<a directory outside src/build*>` builds a self-test variant for the QEMU `mac99` machine,
  where QEMU's OHCI controller stands in for the NEC and a simulated sleep and wake run 90 seconds after startup.
  Adding `UWAKE_QTEST_LOGSMALL=1` caps the log at 120,000 bytes instead of 10,000,000 and trims it only when a write
  would pass that, so a single QEMU run exercises the cap. Adding `UWAKE_QTEST_ALB=1` (1.1) runs the PowerBook5,4's
  four pieces on QEMU's `mac99` without checking the model, with QEMU's VGA standing in for the graphics chip (its
  configuration is zeroed at the simulated wake, so the wake has something to put back). Adding `UWAKE_QTEST_AGP=1` instead
  (2.0) runs the part for other Macs with a Radeon 9500 to 9800: QEMU's VGA and mac-io stand in for the card and Apple's
  AGP bridge, and the simulated wake finds their AGP link off.

## Reproducing the release

The 2.0 release file is `SleepAssistant_2.0.bin`, md5 `80279cd9c41010fbafda7b1475477d3d`. It is this source's
build (md5 `2f50e31f42eeb69e83d65e8de007e360`) passed through `scripts/scrub-build-user.py`, which replaces the build
machine's account name in two file paths that Retro68's prebuilt newlib compiles into the PowerPC code (inert
error-path strings) with a neutral word of the same length. Those 18 bytes are the only difference.

The earlier release files, `SleepAssistant_1.1.bin` (md5 `3f51fabf074109f95213610726cac97a`), `SleepAssistant_1.0.1.bin`
(md5 `49fe590be314c842e2cab6fe010b878d`) and `SleepAssistant_1.0.bin` (md5 `77ed30d195bd5a67fe4860eb78b5b93c`), were made
the same way from the builds of their sources (tags `v1.1`, `v1.0.1` and `v1.0`) that were tested on the hardware.

A rebuild from this source has a different md5 again, because MacBinary stores the file's creation and modification
dates and because those two newlib paths name your own account. Apart from those, every resource (the PowerPC code,
the 68K INIT, the version resources and the icons) is byte-identical to the release's when it is built with the same Retro68:
commit 83b9c8d2c5, with GCC 12.2.0.

## Source

| file | what it is |
|---|---|
| `src/usb_wake_resident.c` | the resident PowerPC driver: the power handlers, the NEC's sleep and wake steps, the put-away hook, the recorder and the log |
| `src/usb_wake_init.c` | the 68K INIT that loads the driver at startup |
| `src/usb_wake.r` | the resources: version, description, the embedded code, the icon family |
| `src/sleep_assistant_icon.r` | the icon family, generated by `scripts/custom-icon-to-r.py` |
| `src/map_scan.h` | the logical-to-physical memory map the recorder reads through |
| `src/usb_wake_resident.exp` | the names the driver exports |
| `src/CMakeLists.txt`, `src/build-usb-wake.sh` | the build |
| `src/scripts/` | the build's helpers: `patch-pef-main.py` (makes the fragment a native driver), `set-custom-icon.py` (the Finder flag, the Mac name and the MacBinary CRC), `check-package.py`, `check-vers.py` and `check-desc.py` (the three checks above); and `scrub-build-user.py` (the publish step above), `custom-icon-to-r.py` (regenerates the icon resources), `test-map-scan.c` (a host test for `map_scan.h`) |

Internal names in the source still say "FW800 USB Wake", the project's working name before it became Sleep Assistant.
