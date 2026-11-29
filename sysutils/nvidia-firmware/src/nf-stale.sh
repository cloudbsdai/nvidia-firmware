#!/bin/sh
#
# Take the products of a build away when the values that were compiled
# into them are not the values of this build.
#
# usage: nf-stale.sh <stamp> <file>...
#
# The version and the directory of the data are values of the caller that
# the generators write into headers.  make decides by the times of the
# files, and a header that was written again does not make the objects of
# an earlier build old in every make.  The stamp holds the two values of
# the build that made the products: when it differs from the values of
# this build, the products are removed, so that the build makes them
# again, and the stamp is written.  A build with the same values leaves
# everything as it is.

set -eu

stamp=${1:-}

if [ -z "${stamp}" ] || [ $# -lt 2 ]; then
	echo "usage: nf-stale.sh <stamp> <file>..." >&2
	exit 1
fi
shift

want="version=${NF_VERSION:-}
data=${NF_DATA_PATH:-}"

if [ -f "${stamp}" ] && [ "$(cat "${stamp}")" = "${want}" ]; then
	exit 0
fi

rm -f "$@"
tmp=$(mktemp "${stamp}.XXXXXX") || exit 1
trap 'rm -f "${tmp}"' EXIT HUP INT TERM
printf '%s\n' "${want}" > "${tmp}"
mv "${tmp}" "${stamp}"
trap - EXIT HUP INT TERM

exit 0
