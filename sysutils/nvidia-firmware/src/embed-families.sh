#!/bin/sh
#
# Turn the family table into a C header.
#
# usage: embed-families.sh <family table> <header>
#
# The tool needs the family table even when the firmware is not installed,
# so the table is compiled into the program as well as installed in the
# share directory.  The table itself stays the one source of truth: this
# script only makes a copy of it for the compiler.

set -eu

src=$1
out=$2

if [ -z "${src}" ] || [ -z "${out}" ]; then
	echo "usage: embed-families.sh <family table> <header>" >&2
	exit 1
fi

# The header is written into a file whose name cannot be guessed and moved
# over the real one when it differs, so that a link in the build directory
# is never written through and a header that did not change keeps its time
# (the objects are not made again for nothing).
tmp=$(mktemp "${out}.XXXXXX") || exit 1
trap 'rm -f "${tmp}"' EXIT HUP INT TERM

{
	echo "/*"
	echo " * Generated from $(basename "${src}") by embed-families.sh."
	echo " * Do not edit; change the family table instead."
	echo " */"
	echo ""
	echo "static const char nf_families_text[] ="
} > "${tmp}"

# The two placeholders keep the escaping of the text simple: a backslash
# and a double quote are the only characters a C string needs them for.
awk '
{
	gsub(/\\/, "@@NFBS@@", $0)
	gsub(/"/, "@@NFDQ@@", $0)
	printf "\"%s\\n\"\n", $0
}
' "${src}" | sed -e 's/@@NFBS@@/\\\\/g' -e 's/@@NFDQ@@/\\"/g' >> "${tmp}"

echo ";" >> "${tmp}"

chmod 644 "${tmp}"
if [ -f "${out}" ] && cmp -s "${tmp}" "${out}"; then
	rm -f "${tmp}"
else
	mv "${tmp}" "${out}"
fi
trap - EXIT HUP INT TERM
