#!/bin/sh
#
# The temporary-file helper of the generators.  It is read with "." by
# embed-families.sh, embed-paths.sh, embed-version.sh and nf-stale.sh.
#
#	nf_gen_begin <file>	make a temporary file next to <file>, whose
#				name cannot be guessed; its path is in
#				${nf_gen_tmp}
#	nf_gen_end <file>	move the temporary file over <file> when
#				the text differs, and drop it when it does
#				not
#
# A link in the build directory is never written through, and a file that
# did not change keeps its time (the objects are not made again for
# nothing).  The temporary file is taken away when the script ends, and a
# signal ends the script: the trap of a signal exits, so that the script
# does not go on and write a file that was cut short.

nf_gen_tmp=

nf_gen_cleanup() {
	if [ -n "${nf_gen_tmp}" ]; then
		rm -f "${nf_gen_tmp}"
	fi
}

nf_gen_begin() {
	nf_gen_tmp=$(mktemp "$1.XXXXXX") || exit 1
	trap nf_gen_cleanup EXIT
	trap 'exit 129' HUP
	trap 'exit 130' INT
	trap 'exit 143' TERM
}

nf_gen_end() {
	chmod 644 "${nf_gen_tmp}"
	if [ -f "$1" ] && cmp -s "${nf_gen_tmp}" "$1"; then
		rm -f "${nf_gen_tmp}"
	else
		mv "${nf_gen_tmp}" "$1"
	fi
	nf_gen_tmp=
	trap - EXIT HUP INT TERM
}
