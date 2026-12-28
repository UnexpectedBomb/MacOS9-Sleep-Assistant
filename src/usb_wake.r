/* FW800 Sleep Assistant packaging (the "FW800 USB Wake" experiment, renamed 2026-11-12 at the user's request): the 68K
 * INIT code resource (usb_wake_init.flt) + the embedded PowerPC resident-driver fragment (usb_wake_resident.pef) as a
 * 'PPC ' (128) resource. The INIT loads it via Get1Resource('PPC ',128) -> GetMemFragment to call InstallMe; InstallMe
 * re-loads the same resource and InstallDriverFromMemory's it as the resident driver (NECQuiet's vehicle). Internal
 * names stay "FW800USBWake" (the driver, its Name Registry node): a second copy under an old file name must see the
 * first one's node and stand down. The file's name is set on the MacBinary by scripts/set-custom-icon.py --name.
 *
 * Version, in every variant: 'vers' 1 has the number in its numeric bytes and in both strings, and nothing else; 'vers' 2 has
 * the product line, "Sleep Assistant " and the number. What a variant is for stands in its log's first line.
 * scripts/check-vers.py refuses a package that says more. */
#include "Retro68.r"
#include "Types.r"
#include "Balloons.r"

type 'INIT' {
	RETRO68_CODE_TYPE
};

resource 'INIT' (128, locked) {
	dontBreakAtEntry, $$read("usb_wake_init.flt");
};

data 'PPC ' (128) {
	$$read("usb_wake_resident.pef")
};

/* The file's own Finder icon: the family at kCustomIconResource (-16455), the user's design (Pi share, "custom icons/
   FW800 Sleep Assistant", its sidecar md5 fb53c9c6), turned into Rez source by scripts/custom-icon-to-r.py and
   committed so the build never needs the share. The other half, the hasCustomIcon Finder flag, is set on the
   MacBinary by scripts/set-custom-icon.py. ⚠ Rez does not track this #include: the build script reruns Rez every time. */
#include "sleep_assistant_icon.r"

#ifdef UWAKE_MODE_B
resource 'vers' (1, "Sleep Assistant") {
	0x01,
	0x00,
	development,
	0x01,
	verUS,
	"1.0d1",
	"1.0d1"
};

resource 'vers' (2, "Sleep Assistant") {
	0x01,
	0x00,
	development,
	0x01,
	verUS,
	"1.0d1",
	"Sleep Assistant 1.0d1"
};
#elif defined(UWAKE_PAINT)
/* uwake22, the DEV build (status row painted): never shipped. d1 of the ship version. */
resource 'vers' (1, "Sleep Assistant") {
	0x02,
	0x00,
	development,
	0x01,
	verUS,
	"2.0d1",
	"2.0d1"
};

resource 'vers' (2, "Sleep Assistant") {
	0x02,
	0x00,
	development,
	0x01,
	verUS,
	"2.0d1",
	"Sleep Assistant 2.0d1"
};
#else
/* ★ 1.0 (user, 2026-11-17: "go ahead with 1.0"), uwake22A. A release shows the plain version and nothing else, as
   AirPort's do (Get Info's Version line = vers 1's long string, Extensions Manager = vers 1's short and vers 2's long,
   Apple System Profiler = the numeric bytes); the build is in the log's banner ("Sleep Assistant 1.0 (uwake22A)"). The
   dev variant above keeps the status row.
   1.0.1 (user, 2026-11-23), uwake27A: the log cap, one file. Numeric 01 01 = 1.0.1.
   1.1d1 (user, 2026-12-16: "Go to SA 1.1"), uwake28A: the PowerBook5,4's pieces. Numeric 01 10, development 1 = 1.1d1; the
   plain version still, as a release shows it.
   1.1 (user, 2026-12-20: "make a release with the latest version"), uwake28A's code: numeric 01 10, release 0.
   2.0 (built 2026-12-27), uwake36A: the PowerBook6,7 too, the AGP link of a Mac with a Radeon 9500 to 9800, and the idle
   sleep repaired for every program (usb_wake_resident.c). Numeric 02 00, release 0. */
resource 'vers' (1, "Sleep Assistant") {
	0x02,
	0x00,
	release,
	0x00,
	verUS,
	"2.0",
	"2.0"
};

resource 'vers' (2, "Sleep Assistant") {
	0x02,
	0x00,
	release,
	0x00,
	verUS,
	"2.0",
	"Sleep Assistant 2.0"
};
#endif

/* What Extensions Manager shows under "Show Item Information" (and Balloon Help over the file in the Finder): the
   file's 'hfdr' -5696 (kHMHelpID), one string, as ATI's own ATI Graphics Accelerator carries it (Extensions Manager reads it
   with GetResource('hfdr', -5696)). Every variant. At most 255 characters; no version in it. Lines break with \r (Return,
   0x0D): Retro68's Rez makes \n a line feed. */
resource 'hfdr' (-5696, purgeable) {
	HelpMgrVersion, hmDefaultOptions, 0, 0,
	{
		HMStringItem {
			"Sleep Assistant\r\rLets the Power Mac G4 MDD FireWire 800, the 15-inch PowerBook G4 (PowerBook5,4) and the "
			"14-inch iBook G4 Mid 2005 (PowerBook6,7) sleep and wake under Mac OS 9, with USB and the graphics card "
			"working after each wake."
		}
	}
};
