#!/usr/bin/env bash
# Puts the plugin folder together for a release zip or a CI artifact:
#
#   ci/package.sh <build dir> <output dir>
#
# <output dir>/meshcentral/ gets the exe, the files Casement reads and the
# licence of the third-party code built into the exe.
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "usage: $0 <build dir> <output dir>" >&2
    exit 2
fi
build=$1
out=$2
root=$(cd "$(dirname "$0")/.." && pwd)
dest="$out/meshcentral"

rm -rf "$dest"
mkdir -p "$dest/licenses"
cp "$build/casement-meshcentral.exe" "$dest/"
for f in plugin.json icon.png LICENSE README.md CHANGELOG.md; do cp "$root/$f" "$dest/"; done

# json.hpp also contains code by other authors under the same MIT terms;
# their copyright lines stand only in json.hpp.
{
    cat "$root/third_party/nlohmann/LICENSE.MIT"
    cat <<'EOF'

nlohmann/json contains code by other authors, under the MIT licence above:

- the UTF-8 decoder by Björn Hoehrmann:
  Copyright (c) 2008-2009 Björn Hoehrmann <bjoern@hoehrmann.de>
- the Grisu2 algorithm by Florian Loitsch, slightly modified:
  Copyright (c) 2009 Florian Loitsch <https://florian.loitsch.com/>
- Hedley by Evan Nemerson:
  Copyright (c) 2016-2021 Evan Nemerson <evan@nemerson.com>
EOF
} > "$dest/licenses/nlohmann-json.txt"

echo "packaged $dest:"
(cd "$dest" && find . -type f | sort)
