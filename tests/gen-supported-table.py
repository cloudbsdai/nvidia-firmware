#!/usr/bin/env python3
"""Print the table of the firmware that the package supports.

The table is made of two files of the port: the pin table, which says
which file belongs to which driver version, and the table of the chip
families, which says which file each family needs for each driver version.

Every family of the table is one row: the lines of products of the
family, the files it needs and the driver branches that ship them.

usage: gen-supported-table.py [versions.list] [families]
       gen-supported-table.py --codes [versions.list] [families]

The --codes option prints the names of the families that the table names,
one per line: the README holds a legend of them, and the check of the
legend needs the names.
"""

import os
import shlex
import sys


def read_pin_table(path):
    """Read the pin table; return the rows in the order of the table."""
    rows = []
    with open(path) as fp:
        for lineno, line in enumerate(fp, 1):
            line = line.strip()
            if not line or line.startswith('#'):
                continue
            fields = line.split()
            if len(fields) != 4:
                raise SystemExit('%s: line %d: a line is a version, a '
                                 'file, a size and a hash' % (path, lineno))
            rows.append(fields)
    return rows


def read_families(path):
    """Read the table of the families.

    Returns two things: the files every family needs for every driver
    version, and the lines of products every family is in.
    """
    images = {}
    series = {}
    for line in open(path):
        fields = shlex.split(line, comments=True)
        if not fields:
            continue
        if fields[0] == 'images' and len(fields) >= 4:
            version, family = fields[1], fields[2]
            for name in fields[3:]:
                images.setdefault((version, name), []).append(family)
        elif fields[0] == 'product' and len(fields) >= 4:
            family = fields[3]
            if fields[2] not in series.setdefault(family, []):
                series[family].append(fields[2])
    return images, series


def branch_key(branch):
    return (not branch.isdigit(), int(branch) if branch.isdigit() else 0,
            branch)


def build_rows(rows, images):
    """Return {family: {image: set of driver branches}}."""
    out = {}
    for version, name, _size, _sha in rows:
        branch = version.split('.')[0]
        for family in images.get((version, name), []):
            out.setdefault(family, {}).setdefault(name, set()).add(branch)
    return out


def label(name, have, every):
    """The file, with its branches when not every branch ships it."""
    if have == every:
        return '`%s`' % name
    ordered = sorted(have, key=branch_key)
    return '`%s` (%s only)' % (name, ', '.join(ordered))


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    port = os.path.join(root, 'sysutils', 'nvidia-firmware')
    args = sys.argv[1:]
    codes_only = False
    if args and args[0] == '--codes':
        codes_only = True
        args = args[1:]
    table = args[0] if len(args) > 0 else os.path.join(
        port, 'files', 'versions.list')
    families = args[1] if len(args) > 1 else os.path.join(
        port, 'src', 'nvidia-firmware.families')

    rows = read_pin_table(table)
    images, series = read_families(families)

    if codes_only:
        names = set()
        for version, name, _size, _sha in rows:
            for family in images.get((version, name), []):
                names.add(family)
        for family in sorted(names):
            print(family)
        return 0

    # One row for every family: the cards of the family, the images it
    # needs and the driver branches (the major version) that ship them.
    # No hash and no size: both are in "nvidia-firmware list".
    print('| Family | Example cards | Firmware | Driver branches |')
    print('|---|---|---|---|')
    for family, files in sorted(build_rows(rows, images).items()):
        every = set().union(*files.values())
        cards = ', '.join(series.get(family, [])) or '-'
        names = ', '.join(label(n, b, every) for n, b in sorted(files.items()))
        branches = ', '.join(sorted(every, key=branch_key))
        print('| `%s` | %s | %s | %s |' % (family, cards, names, branches))
    return 0


if __name__ == '__main__':
    sys.exit(main())
