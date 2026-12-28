# MacOS9-Sleep-Assistant

A **Mac OS 9 system extension that lets a G4 Mac with an NEC USB 2.0 controller sleep and wake properly.** On the Power Mac G4 "Mirrored Drive Doors" FireWire 800 (PowerMac3,6), a Mac OS 9 deep sleep used to end
in a hang and/or a dead keyboard and mouse. With Sleep Assistant installed, Special > Sleep, Energy Saver's idle sleep
and the power key all work: a key on the USB keyboard wakes the Mac, the keyboard and mouse keep working, and USB
disks stay mounted. It also works on two laptops that have been made to run Mac OS 9: the 15-inch PowerBook G4 1.5 GHz and the
14-inch iBook G4 Mid 2005.

Apple never supported Mac OS 9 on the FW800 MDD. Its USB ports are on a separate NEC chip that loses its state in
deep sleep, and Apple's stock OS 9 USB driver does not know how to handle this correctly. Sleep Assistant prepares the chip before the sleep so that it keeps its state, turns on USB remote wakeup
so a key can wake the Mac, and checks the chip again at the wake before handing it back to Apple's driver.

> **Status: 2.0. It works on real hardware, on three Macs running Mac OS 9.2.2:** the Power Mac G4 MDD FireWire 800, the
> 15-inch aluminum PowerBook G4 1.5 GHz (PowerBook5,4) and, new in 2.0, the 14-inch iBook G4 Mid 2005 (PowerBook6,7). The
> two laptops need more than this extension; see [Compatible G4 Macs](#compatible-g4-macs). The MDD works with the
> community's Mac OS ROM for this Mac, which is on macos9lives' [disc for unsupported G4s](https://macos9lives.com/downloads-macos9), and with the USB 2.0 ROM from
> [MacOS9-USB2-EHCI](https://github.com/UnexpectedBomb/MacOS9-USB2-EHCI), alongside AirPort Extreme, Bluetooth and the FireWire 800
> fix. With 2.0 I tried Special > Sleep, server volumes and the Radeon on the
> MDD. The rest was tested there with 1.0: both ROMs, the USB 2.0 driver, idle sleep, the front button, Bluetooth and USB
> disks. The code for USB has not changed since. It is a hobby project, offered as-is; see [Known issues](#known-issues).

## What it does

At every sleep (chosen from the Special menu, Energy Saver's idle sleep, or the tower's front power button):

- **Puts mounted server volumes away first** (AppleShare), so the Mac does not wake to a dead connection. USB disks
  stay mounted. When Mac OS is going to refuse an idle sleep anyway (for example while File Sharing is on), nothing
  is put away.
- **Arms the NEC controller to keep its state** through the deep sleep, the way Apple's own USB keeps power on the
  earlier G4s.
- **Turns on USB remote wakeup** on the controller the keyboard is on, so a key press wakes the Mac. A Bluetooth
  controller can wake it too, if you allow that in the Bluetooth control panel.
- **If the USB 2.0 driver is running,** suspends its ports and halts it cleanly, and resumes it in place at the wake,
  so a USB 2.0 disk stays mounted too.

At every wake it puts back anything the sleep did lose, then hands the controllers back to Apple's driver. If a Mac with the
NEC chip has a Radeon 9500 to 9800 card, it also turns the card's AGP link on again: Mac OS 9 leaves it off after a wake, and
my [3D extension for the Radeon 9550 and 9600](https://github.com/UnexpectedBomb/MacOS9-Radeon-R3xx) needs it. I tried this
with a 9600 in the MDD.

It also lets **Energy Saver's idle sleep** work with the USB 2.0 driver installed: the driver's background keepalive
no longer counts as "activity". Since 2.0 this works whichever program is in front. I tested that on the PowerBook, with a
test extension that sends the same kind of request, and not yet with the USB 2.0 driver itself.

Sleep Assistant writes a log called `Sleep Assistant Log` to the System Folder, about six minutes after each wake. It records
what happened at sleep and wake; send this log if you are reporting a problem. It grows by roughly 100
to 200 KB per wake, and it keeps itself under 10 MB: when it nears 10 MB, the next startup or wake removes its oldest
part, so it always holds the most recent 9 to 10 MB. Delete it whenever you like and a new one is started.

## Compatible G4 Macs

Sleep Assistant does not make a Mac sleep; it just keeps the NEC USB chip working through sleep, preventing a crash.
It can help a G4 only if:

1) Mac OS 9 can put that Mac to sleep, by itself or with patches made for that very model
2) The Mac's USB is on the NEC chip.

| Mac | Processor | NEC USB 2.0 | Patched CPU plugin required | Sleep Assistant |
|---|---|---|---|---|
| Power Mac G4 MDD FireWire 800 (PowerMac3,6) | 7455 | Yes | No | **tested, works** |
| iMac G4 15-inch 1.0 GHz, 17- and 20-inch 1.25 GHz (2003, PowerMac6,3) | 7445 (7455 family) | Yes | No | **untested**, may hang: reports welcome |
| AlBook G4 12-inch 867 MHz (PowerBook6,1), 17-inch 1.0 GHz (PowerBook5,1) | 7455 | No (USB 1.1) | No | nothing for it to do |
| AlBook G4 15-inch 1.5 GHz (PowerBook5,4) | 7447A | Yes | Yes | **tested, works**\* |
| AlBook G4 15-inch 1.33 GHz (also PowerBook5,4) | 7447A | Yes | Yes | may work, **untested**\* |
| iBook G4 14-inch, Mid 2005 (PowerBook6,7) | 7447A | Yes | Yes | **tested, works**\* |
| iBook G4 12-inch, Mid 2005 (also PowerBook6,7) | 7447A | Yes | Yes | may work, **untested**\* |
| iBook G4 of 2003 (PowerBook6,3) | 7455 family | Yes | No | **DO NOT USE**\* |
| Mac mini G4 | 7447A | Yes | No | **DO NOT USE** yet, support is planned\* |
| AlBook G4 (Sep 2003 onwards, other models), iBook G4 of 2004 (PowerBook6,5), eMac 1.25/1.42 GHz | 7447 or 7447A | Yes | Yes | **DO NOT USE**\* |

\* Mac OS 9's CPU plugin, the file **Apple CPU Plugins** in Extensions > Multiprocessing, was made for older processors. To sleep, the
PowerBook5,4 and the PowerBook6,7 need a copy of it patched for their 7447A, **and** a Mac OS ROM file patched for that model's sleep. (For
the 12-inch iBook there is another way too, see below.) Mine for the PowerBook5,4 and the 14-inch iBook are in
[MacOS9-G4-Laptop-ROMs](https://github.com/UnexpectedBomb/MacOS9-G4-Laptop-ROMs), which has a page for each of the two. With a
ROM that is not patched for their sleep, take the CPU plugin out altogether: with Apple's own copy and with the patched one, my
PowerBook froze at startup.

On the Macs marked DO NOT USE, leave out both Sleep Assistant and the patched plugin. The plugin alone was not enough even on my
laptops, and on another AlBook it would most likely freeze the startup. (The Mac mini's usual Mac OS ROM works around Apple's plugin, but its sleep needs other fixes.) Without fixes made for that very
model, a sleep can crash or hang these Macs, or Energy Saver reports missing software; that is why the Mac Mini's OS 9 installer removes
Energy Saver. Sleep Assistant cannot fix that (for now). With it, background requests from drivers no
longer keep the Mac awake, so the Mac could even start a sleep by itself, and crash. I am currently working on a sleep fix for the G4 Mini specifically, which I'm hoping will unlock many other G4 machines if successful. I plan to add Mac mini support in the next release of Sleep Assistant, probably 2.1. Stay tuned!

The 2003 iMac has the same I/O chip as my two laptops. Their sleep hung at that chip's own USB controller, until Sleep Assistant learned
to handle it on those two models. So the iMac's first sleep may hang too: save your work before you try it.

Two laptops with a 7447A do sleep: the 15-inch aluminum PowerBook G4 1.5 GHz (PowerBook5,4), since 1.1, and the 14-inch
iBook G4 Mid 2005 (PowerBook6,7), since 2.0. With the ROM and the plugin installed, Sleep Assistant does what else their sleep and
wake need: a USB controller's clock, the graphics chip's settings and its AGP link, and on the PowerBook its CardBus bridge's settings. On
the iBook it also turns off one feature of the AGP link, fast writes, from shortly after each start (11 to 18 seconds in my
logs): with it on, the iBook drew wrong pixels after a wake. On other Macs it does none of this, but for the AGP link of a Radeon
9500 to 9800 (see above).

| | PowerBook G4 15-inch 1.5 GHz | iBook G4 14-inch Mid 2005 |
|---|---|---|
| Special > Sleep | works | works |
| Energy Saver's idle sleep | works, but see [Known issues](#known-issues) about Bluetooth | works until the trackpad has been used; see [Known issues](#known-issues) |
| Closing the lid | does nothing on mine, in Mac OS X either, so that is a fault of my PowerBook; untested on another | works |

The 12-inch iBook G4 of the same year has the same model identifier and the same graphics chip, so Sleep Assistant treats it
the same way, but I haven't gotten any reports from one yet. Bruno Castelló's [MacOS9-Sleep](https://github.com/brunocastello/MacOS9-Sleep)
is made for that iBook and tested on it, and its release page has or names all that it needs. Install one of the two, not both.

The 15-inch PowerBook G4 1.33 GHz of 2004 is a PowerBook5,4 too, so Sleep Assistant treats it like the 1.5 GHz one. It would
need the same ROM and plugin, and I haven't gotten any reports from one yet.

On a G4 without the NEC chip, Sleep Assistant installs nothing and does nothing. An NEC USB 2.0 card in a slot counts as the
chip, though: with one, it does install itself. I haven't gotten any reports of that yet, so leave it out if your Mac sleeps without
it.

## Install

**On the PowerBook5,4 and the iBook G4 Mid 2005,** follow the laptop's page in
[MacOS9-G4-Laptop-ROMs](https://github.com/UnexpectedBomb/MacOS9-G4-Laptop-ROMs) instead: there, three files have to go in together.

1. Download `SleepAssistant_2.0.bin` from [Releases](../../releases) and expand it with StuffIt Expander. You get
   one file, **Sleep Assistant**, with the Energy Saver icon.
2. Check its Get Info: the version reads **2.0**.
3. Drop it into the **Extensions** folder in the System Folder, and restart. Updating from an earlier version: replace the old file
   in the Extensions folder with the new one, and restart. Your existing log carries on; if it is over 10 MB, the
   first startup removes its oldest part.
4. Sleep as usual. Wake it with a key on a USB keyboard, the power button, or (if allowed) a Bluetooth keyboard or
   mouse.

On the MDD it works with or without the USB 2.0 driver, on the community's Mac OS ROM or the USB 2.0 ROM. Install one copy only; a
second copy stands down. To remove it, drag it out of the Extensions folder and restart.

## Known issues

- **FireWire 800 disks with the USB 2.0 driver running.** One LaCie FireWire 800 disk, connected FW800-to-FW800, often
  stopped responding after a wake while the USB 2.0 driver was running: Apple's "A FireWire disk has stopped
  responding" alert stayed up until its cable was unplugged and plugged back in. That disk has since failed outright,
  so this may have been the disk, but it was never seen without the USB 2.0 driver running. To avoid it, eject
  FireWire disks before sleeping, or connect them FW400. If the alert does stay, unplug the FireWire cable for a few
  seconds and plug it back in.
- **Server volumes are put away at every sleep**; mount them again after the wake.
- **Idle sleep and Bluetooth on the PowerBook.** USB Bluetooth Support 18.7 and older from
  [MacOS9-Bluetooth](https://github.com/UnexpectedBomb/MacOS9-Bluetooth) keep the 15-inch PowerBook from going to sleep by
  itself; Special > Sleep works. The next version of that driver fixes this. With 18.7 the iBook should have the same
  problem; I have not tried it.
- **The iBook's trackpad.** Mac OS 9 drives it only as a very slow mouse. Bruno Castelló's
  [MacOS9-Trackpad](https://github.com/brunocastello/MacOS9-Trackpad) is a real driver for it, and I had its version 1.1 or a
  changed copy of it installed in all my sleep tests on the iBook. With it, two things can happen:
  - Once the trackpad has been touched, it sends to the Mac all the time. Mac OS 9 takes that for activity, so the iBook then
    hardly ever goes to sleep by itself. Special > Sleep and the lid still work.
  - With 1.1, a sleep could leave the trackpad dead until the next restart. Since 1.4 the driver resets the trackpad's USB port
    when it does not answer after a wake. That version is made to go with MacOS9-Sleep, and I have not tried it with Sleep
    Assistant.

  Trackpad Driver 1.2.2 in [MacOS9-G4-Laptop-ROMs](https://github.com/UnexpectedBomb/MacOS9-G4-Laptop-ROMs) is Bruno's 1.1 with my repairs
  for both. It brings the trackpad back after a sleep. It also silences it a minute after the last touch, so the iBook should then go
  to sleep by itself, but I have not checked that yet.
- **Not tested on the laptops yet:** a sleep on battery power, and one with a card in the PowerBook's PC Card slot.

## Versions

- **2.0**: the 14-inch iBook G4 Mid 2005 (PowerBook6,7) sleeps and wakes, given its patched Mac OS ROM and CPU plugin.
  Energy Saver's idle sleep works with the USB 2.0 driver whichever program is in front (tested on the PowerBook with a test
  extension, see above). In 1.0, 1.0.1 and 1.1 it worked only
  while one certain program was in front, usually the Finder; with another one there, the Mac could dim its screen and never
  sleep. On a Mac with the NEC chip, a Radeon 9500 to 9800 card's AGP link is turned on again after a wake (tried with a 9600
  in the MDD). The steps for the USB chip are unchanged.
- **1.1**: the 15-inch aluminum PowerBook G4 1.5 GHz (PowerBook5,4) sleeps and wakes with Special > Sleep, given its
  patched Mac OS ROM and CPU plugin (see [Compatible G4 Macs](#compatible-g4-macs)). On every other Mac, 1.1 reads
  the model at startup, logs one line, and runs 1.0.1's sleep and wake code unchanged.
- **1.0.1**: the log keeps itself under 10 MB by removing its oldest part (see above); 1.0's log had no limit.
  Nothing else changed: the sleep and wake code is 1.0's.
- **1.0**: the first release.

## How it works

Sleep Assistant is a small 68K INIT that loads a resident PowerPC native driver at startup. The driver registers two
power handlers with Mac OS's Native Power Manager: one runs before Apple's USB handlers at the sleep and at the wake,
the other after them. On the two laptops there is a third, for the graphics chip.

- **At the sleep,** after Apple's USB driver has suspended the bus, it arms each of the NEC's two USB 1.1 (OHCI)
  functions for PCI power management (PME enabled, D3hot). Armed like that, the NEC keeps its controller state and
  its port power through the deep sleep, where unarmed it loses everything. On the keyboard's function it sets the
  controller's remote-wakeup bits. A running USB 2.0 (EHCI) function gets its ports suspended, is halted and is put
  in D3hot.
- **At the wake** it brings each function back to D0 and restores its PCI configuration (the command register is
  what the sleep resets), restores the OHCI registers only if they were lost, and resumes the EHCI's ports in place.
  Apple's driver then carries on as if nothing happened.
- **Before the sleep,** a hook in the Power Manager's sleep path puts server volumes away, before Mac OS decides
  whether the sleep may go ahead.

Two notes in `docs/` explain the Mac OS side: why, with some drivers installed, only the display ever slept
([NPM-IDLE-TIMER.md](docs/NPM-IDLE-TIMER.md): every Notification Manager request counts as activity), and what
decides whether Mac OS 9 lets a sleep go ahead ([NPM-CHECKAPPLETALK.md](docs/NPM-CHECKAPPLETALK.md)).

## Building

See [BUILD.md](BUILD.md). The release file is built from this source: rebuilding it gives byte-identical code and
resources, apart from the file dates and two toolchain file paths that BUILD.md explains.

## Credits and license

Original work, released under the **MIT License**; see [LICENSE](LICENSE). Linux's `ohci-hcd` and `ehci-hcd` suspend
and resume paths were the reference for the controller steps, its `uninorth-agp` driver was the one for the AGP bridge's
registers, and Elliot Nunn's ROM tools made the Power Manager's code readable.

The icon is Apple's Energy Saver control strip module icon. Energy Saver is a trademark of Apple Inc. This is an
independent, unofficial extension, not affiliated with or endorsed by Apple.

## Related

- [MacOS9-G4-Laptop-ROMs](https://github.com/UnexpectedBomb/MacOS9-G4-Laptop-ROMs): two Mac OS ROM files, one for the
  aluminum PowerBook G4 and one for the iBook G4 of mid 2005, and what else these laptops need
- [MacOS9-Radeon-R3xx](https://github.com/UnexpectedBomb/MacOS9-Radeon-R3xx): 3D games and faster windows on the Radeon 9550 and 9600 and
  their mobile versions
- [MacOS9-USB2-EHCI](https://github.com/UnexpectedBomb/MacOS9-USB2-EHCI): USB 2.0 for Mac OS 9
- [MacOS9-FW800-FireWire](https://github.com/UnexpectedBomb/MacOS9-FW800-FireWire): the FireWire 800 fix for the MDD
- [MacOS9-Airport-Extreme](https://github.com/UnexpectedBomb/MacOS9-Airport-Extreme): AirPort Extreme for Mac OS 9
- [MacOS9-Bluetooth](https://github.com/UnexpectedBomb/MacOS9-Bluetooth): Bluetooth for Mac OS 9
