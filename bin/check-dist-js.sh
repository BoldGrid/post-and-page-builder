#!/usr/bin/env bash
#
# Syntax-check the built JavaScript bundles with `node --check`.
#
# The build can exit 0 and still write a bundle that does not parse, which stops the editor from loading.
# Fails when any bundle has a syntax error and when no bundle is found.
#
# Usage: bin/check-dist-js.sh [directory]   (default: assets/dist in this repository)
#
set -euo pipefail
shopt -s nullglob

dist_dir="${1:-$(dirname "$0")/../assets/dist}"
files=( "$dist_dir"/*.min.js )

if [ "${#files[@]}" -eq 0 ]; then
	echo "error: no *.min.js files in $dist_dir (run npm run build first)" >&2
	exit 1
fi

# Bundles are lines of up to several MB. Node loses the end of its message, which names the error, when it
# writes that much to a pipe, so capture it in a file and shorten the lines.
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

status=0
for file in "${files[@]}"; do
	if ! node --check "$file" 2> "$log"; then
		cut -c1-300 "$log" >&2
		echo "error: $file is not valid JavaScript" >&2
		status=1
	fi
done

if [ "$status" -eq 0 ]; then
	echo "Checked ${#files[@]} JavaScript bundles with node $(node --version)."
fi
exit "$status"
