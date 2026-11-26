#!/usr/bin/env bash
# Builds every reports/<name>/main.typ to <out>/<name>.pdf, then combines
# them into <out>/4-ais-3-problems.pdf: a cover with contents, the comparison
# first, then the self-reports in alphabetical order.
#
# Usage: scripts/build.sh [out-dir]    (default: dist)
# Needs typst, and pdfinfo + pdfunite from poppler-utils.
set -euo pipefail

cd "$(dirname "$0")/.."
out=${1:-dist}
book="$out/4-ais-3-problems.pdf"
mkdir -p "$out"

names=()
for src in $(find reports -name main.typ | sort); do
    name=$(basename "$(dirname "$src")")
    if [[ " ${names[*]} " == *" $name "* ]]; then
        echo "error: two papers would both be published as $name.pdf" >&2
        exit 1
    fi
    echo "compiling $src -> $out/$name.pdf"
    typst compile "$src" "$out/$name.pdf"
    names+=("$name")
done

# The comparison opens the book; the self-reports follow alphabetically.
ordered=()
for name in "${names[@]}"; do [ "$name" = comparison ] && ordered+=("$name"); done
for name in "${names[@]}"; do [ "$name" != comparison ] && ordered+=("$name"); done

field() { pdfinfo "$1" | sed -n "s/^$2: *//p"; }

# The contents need each paper's first page, which depends on how long the
# cover is, so compile the cover until its page count stops changing.
cover="$out/.cover.pdf"
cover_pages=1
while :; do
    page=$((cover_pages + 1))
    entries="["
    for name in "${ordered[@]}"; do
        pdf="$out/$name.pdf"
        entry=$(python3 -c 'import json, sys; print(json.dumps({"title": sys.argv[1], "author": sys.argv[2], "page": int(sys.argv[3])}))' \
            "$(field "$pdf" Title)" "$(field "$pdf" Author)" "$page")
        entries+="$entry,"
        page=$((page + $(field "$pdf" Pages)))
    done
    entries="${entries%,}]"
    typst compile --input "papers=$entries" book/cover.typ "$cover"
    actual=$(field "$cover" Pages)
    [ "$actual" = "$cover_pages" ] && break
    cover_pages=$actual
done

pdfs=()
for name in "${ordered[@]}"; do pdfs+=("$out/$name.pdf"); done
pdfunite "$cover" "${pdfs[@]}" "$book"
rm -f "$cover"
echo "built $book ($(field "$book" Pages) pages)"
