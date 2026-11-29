# nvidia-firmware

The `nvidia-firmware` tool fetches the NVIDIA GSP firmware that the
graphics adapters of a machine need and places it in
`/boot/firmware/nvidia`.

The firmware is not in the package.  The tool fetches the file the
adapters need from NVIDIA, checks its size and its hash against the pin
table of the package, and only then puts it in place.  A file that does
not match is never placed, and nothing of it is left behind.

## Installing

With a package repository that carries the package:

    pkg install nvidia-firmware

Or from the checkout of this repository, with the ports framework of
FreeBSD, from the directory of the port:

    cd sysutils/nvidia-firmware
    make install

The installation needs the rights of root: run it as root, or with
`doas` (`doas make install`).  `doas` asks for your own password, and
only when the rule of `/usr/local/etc/doas.conf` asks for it.

The installation fetches the firmware that the adapters of the machine
need.  A machine that has no network cannot fetch it: the package is
installed anyway, and the firmware is fetched later with
`nvidia-firmware fetch`, or taken from a directory of your own with
`nvidia-firmware fetch --from DIR`.  `nvidia-firmware status` says what
is in `/boot/firmware/nvidia`.
The rule of `devd` fetches it again when a graphics adapter is attached
to the machine.

The nvidia module has to be unloaded before the tool can take a file away
from `/boot/firmware/nvidia`.

The commands that change `/boot/firmware/nvidia` need the rights of root:
run them as root or with `doas`.  A command that cannot take the lock of
the tool says so.

## The tool

`nvidia-firmware` is in `/usr/local/sbin`.

| Command | What it does |
|---|---|
| `nvidia-firmware detect` | places the files the adapters of the machine need and takes the ones that are not needed away |
| `nvidia-firmware fetch` | places the files the adapters of the machine need and takes nothing away |
| `nvidia-firmware list` | lists the files of the pin table and whether they are in place |
| `nvidia-firmware list --supported` | lists the firmware the package supports |
| `nvidia-firmware list --cards` | lists the adapters of the machine |
| `nvidia-firmware status` | shows what is in `/boot/firmware/nvidia` |
| `nvidia-firmware verify` | checks the files in `/boot/firmware/nvidia` against the pin table |
| `nvidia-firmware install --all` | places every file of the driver version and marks them forced |
| `nvidia-firmware remove FILE` | takes a file away |
| `nvidia-firmware clean` | takes every file the tool placed away |
| `nvidia-firmware --version` | prints the version of the package |

Every command that changes something accepts `-n`, which prints what it
would do and changes nothing.  The manual page of the tool tells more:
`man nvidia-firmware`.

### What the commands print

`detect` prints the driver version it used, the number of adapters it
found, and every file it placed or took away:

    version: 620.73.04
    cards: 1
    placed: gsp_ga10x.bin
    removed: gsp_tu10x.bin

`list` prints the pin table: one line per file with the version, the
file, the size, the first twelve characters of the hash and whether it
is in place, and under it the families the file serves and the adapters
that need it.  The JSON holds the whole hash.  `list --supported` prints the firmware the package supports and
nothing else, and `list --cards` prints the adapters of the machine
with the files each of them needs.

`status` prints the directory that holds the firmware, whether the
no-delete setting is on, and one line per file with its version, its
size and the adapter it serves.

`verify` prints the result of the check and the number of errors:

    verify: ok (0 errors)

`install` prints the files it placed, or, with `-n`, the files it would
place.  `remove` and `clean` print the file they took away:

    removed: gsp_ga10x.bin

A command that fails says why on the standard error, with the name of
the program in front of the line.  The exit status is 0 when the command
did what it was asked to do, 1 when it failed (a file that does not
match the pin table is one), 2 when it was used wrongly (an option or a
word the command does not take), 3 when the firmware could not be had
(no network, no `fetch` or `tar`, a directory that does not hold the file,
an architecture NVIDIA publishes no release for) and 4 when another run of
the tool holds the lock.  A size cap, a write error and a file that does not
match the pin table are status 1.  The installation of the package goes on
without the firmware on status 3 and on status 4 (the package is good, and
the firmware is fetched when the command is run again) and fails on any
other failure of the fetch.

`-n` fetches nothing: it says what the command would place and changes
nothing.

The firmware is fetched from the `x86_64` release of NVIDIA.  The firmware
is the same file on every architecture, so the amd64 and the arm64 machines
use the same release and the same pin table.  A machine of another
architecture takes the release from a directory of its own with
`nvidia-firmware fetch --from DIR`.

The tool removes the files it placed that no adapter of the machine
needs.  To keep them, run `detect --no-delete` or set
`nvidia_firmware_no_delete="YES"` in `/etc/rc.conf`.

### When the machine has no network

The tool takes the files from a directory of your own:

    nvidia-firmware fetch --from /var/tmp/firmware

The directory holds the files themselves, either flat or in a directory
per driver version.

## The firmware the package supports

Every file of the list below is fetched from NVIDIA and is checked
against the pin table of the package before it is placed.  The list
names the driver release every file belongs to, its size and the chips
it serves.  The hash of every file is in the pin table, and
`nvidia-firmware list --json` prints it.

The list is generated from the files of the package, and it is checked
against them: the two are always the same, and the list is not written
by hand.

<!-- BEGIN SUPPORTED FIRMWARE -->
- `gsp_tu10x.bin` of the driver release 580.178.04, 30483544 bytes: TU10x (Quadro RTX, TITAN RTX, RTX 20xx, GTX 16xx), GA100
- `gsp_ga10x.bin` of the driver release 580.178.04, 75028464 bytes: GA10x (RTX 30xx, RTX A-series), AD10x (RTX Ada, RTX 3050 A, RTX 40xx), GH100, GB20x (Blackwell, RTX PRO, RTX Spark, RTX 6000D, RTX 50xx)
- `gsp_tu10x.bin` of the driver release 620.73.04, 16700304 bytes: TU10x (Quadro RTX, TITAN RTX, RTX 20xx, GTX 16xx), GA100
- `gsp_ga10x.bin` of the driver release 620.73.04, 18278552 bytes: GA10x (RTX 30xx, RTX A-series), AD10x (RTX Ada, RTX 3050 A, RTX 40xx), GH100, GB20x (Blackwell, RTX PRO, RTX Spark, RTX 6000D, RTX 50xx)
- `ucodes_tu10x.bin` of the driver release 620.73.04, 12532480 bytes: TU10x (Quadro RTX, TITAN RTX, RTX 20xx, GTX 16xx), GA100
- `ucodes_ga10x.bin` of the driver release 620.73.04, 56128512 bytes: GA10x (RTX 30xx, RTX A-series), AD10x (RTX Ada, RTX 3050 A, RTX 40xx), GH100, GB20x (Blackwell, RTX PRO, RTX Spark, RTX 6000D, RTX 50xx)
<!-- END SUPPORTED FIRMWARE -->

### The GPU families

The table names the families of the chips the files serve.  These are the
names NVIDIA gives them:

| Family | What it is |
|---|---|
| `TU10x` | Turing: the RTX 20 series, the GTX 16 series, the TITAN RTX and the Quadro RTX cards |
| `GA100` | The datacentre family: the A100, the A30 and the A800 |
| `GA10x` | The consumer and workstation family: the RTX 30 series and the RTX A series |
| `AD10x` | Ada: the RTX 40 series, the RTX 3050 A and the RTX Ada workstation cards |
| `GH100` | Hopper: the H100, the H200, the H800 and the GH200 |
| `GB20x` | Blackwell: the RTX 50 series, the RTX PRO Blackwell cards, the RTX Spark and the RTX 6000D |

The file of a family is named after it: `gsp_tu10x.bin` is the file of the
`TU10x` family, and `ucodes_ga10x.bin` holds the microcode of the `GA10x`
family.  The driver of the native FreeBSD stack reaches the RTX 30 series
and newer today.

## Removing it

The nvidia module has to be unloaded before the firmware can be taken
away.  `kldstat -m nvidia` says whether the module is loaded.  When it
is:

    doas kldunload nvidia

A module that is busy refuses to be unloaded: stop the graphical session
that uses it first.

Then the package goes, and the files of `/boot/firmware/nvidia` that the
tool placed go with it:

    doas pkg delete nvidia-firmware

Every command of this section needs the rights of root: run them as
root, or with `doas`.  A file that the tool did not place belongs to
somebody else and is left where it is.

`nvidia-firmware clean` takes the same files away and leaves the package
where it is.  It needs the rights of root as well, and the module has to
be unloaded too.

## Licence

The firmware is NVIDIA's and the NVIDIA Driver License Agreement covers
it.  The package installs the agreement with it, in
`/usr/local/share/licenses/nvidia-firmware-*/NVIDIA`.
`pkg info -l nvidia-firmware` lists the files of the package.

The tool is under the BSD 2-Clause licence, Copyright (c) 2026 REVYTECH,
Inc.

Prepared by REVYTECH, Inc.
