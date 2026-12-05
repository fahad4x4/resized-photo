#!/usr/bin/env bash
# Shrink the images in the current folder, keeping the same names inside resized/.
# Author: Fahad ALGhathbar (فهد الغثبر) — MIT Licence
# Repository: https://github.com/fahad4x4/resized-photo

set -euo pipefail

VERSION="1.1.0"
PROG=${0##*/}

PERCENT=50
MAX_WIDTH=""
QUALITY=85
OUTDIR="resized"
FORCE=0
STRIP=1
DRY_RUN=0
QUIET=0

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_OK=$'\033[0;32m'; C_WARN=$'\033[1;33m'; C_ERR=$'\033[0;31m'; C_N=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_ERR=""; C_N=""
fi

note() { if (( QUIET == 0 )); then printf '%s\n' "$*"; fi; return 0; }
ok()   { if (( QUIET == 0 )); then printf '%s%s%s\n' "$C_OK" "$*" "$C_N"; fi; return 0; }
warn() { printf '%s%s%s\n' "$C_WARN" "$*" "$C_N" >&2; }
die()  { printf '%s%s%s\n' "$C_ERR" "$*" "$C_N" >&2; exit 1; }

usage() {
    cat <<EOF
${PROG} ${VERSION} — shrink the images in this folder into $OUTDIR/

Usage: ${PROG} [options]

Options:
  -h, --help          show this help and exit
  -V, --version       show the version and exit
  -p, --percent N     scale to N% of the original size (default: 50)
  -w, --max-width PX  never exceed this width, whatever --percent says
  -Q, --quality N     JPEG/WebP quality, 1-100 (default: 85)
      --keep-metadata keep EXIF/ICC data (default: removed)
  -o, --out DIR       output folder (default: resized)
  -f, --force         overwrite files that already exist in the output folder
  -n, --dry-run       show what would be written, change nothing
  -q, --quiet         print warnings and errors only

Works with ImageMagick 7 (magick) and 6 (convert). JPEG, PNG and WebP are
handled. Files already in the output folder are skipped unless --force.

Exit codes:
  0  every image was resized (or skipped)
  1  at least one image failed
EOF
}

while (( $# )); do
    case $1 in
        -h|--help)         usage; exit 0 ;;
        -V|--version)      printf '%s %s\n' "$PROG" "$VERSION"; exit 0 ;;
        -p|--percent)      [[ -n "${2:-}" ]] || die "--percent needs a number"; PERCENT=$2; shift ;;
        --percent=*)       PERCENT=${1#*=} ;;
        -w|--max-width)    [[ -n "${2:-}" ]] || die "--max-width needs a pixel value"; MAX_WIDTH=$2; shift ;;
        --max-width=*)     MAX_WIDTH=${1#*=} ;;
        -Q|--quality)      [[ -n "${2:-}" ]] || die "--quality needs a number"; QUALITY=$2; shift ;;
        --quality=*)       QUALITY=${1#*=} ;;
        --keep-metadata)   STRIP=0 ;;
        -o|--out)          [[ -n "${2:-}" ]] || die "--out needs a folder"; OUTDIR=$2; shift ;;
        --out=*)           OUTDIR=${1#*=} ;;
        -f|--force)        FORCE=1 ;;
        -n|--dry-run)      DRY_RUN=1 ;;
        -q|--quiet)        QUIET=1 ;;
        *)                 die "Unknown option: $1 (try: $PROG --help)" ;;
    esac
    shift
done

if ! [[ "$PERCENT" =~ ^[0-9]+$ ]] || (( PERCENT < 1 || PERCENT > 100 )); then
    die "--percent must be a whole number between 1 and 100 (got: $PERCENT)"
fi
if ! [[ "$QUALITY" =~ ^[0-9]+$ ]] || (( QUALITY < 1 || QUALITY > 100 )); then
    die "--quality must be a whole number between 1 and 100 (got: $QUALITY)"
fi
if [[ -n "$MAX_WIDTH" ]] && { ! [[ "$MAX_WIDTH" =~ ^[0-9]+$ ]] || (( MAX_WIDTH < 1 )); }; then
    die "--max-width must be a positive whole number (got: $MAX_WIDTH)"
fi

# ImageMagick 7 ships `magick`, 6 ships `convert`.
if command -v magick > /dev/null 2>&1; then
    IM=(magick)
elif command -v convert > /dev/null 2>&1; then
    IM=(convert)
else
    die "ImageMagick is not installed (neither 'magick' nor 'convert' found)"
fi

shopt -s nullglob nocaseglob
files=( *.jpg *.jpeg *.png *.webp )
if (( ${#files[@]} == 0 )); then
    die "No images found in this folder"
fi

# Warn instead of silently overwriting when two names collapse into one output name.
basenames=()
for file in "${files[@]}"; do
    basenames+=( "${file%.*}" )
done
for name in "${basenames[@]}"; do
    count=0
    for other in "${basenames[@]}"; do
        [[ "$name" == "$other" ]] && count=$(( count + 1 ))
    done
    if (( count > 1 )); then
        warn "Note: '$name' appears with more than one extension; each keeps its own extension in $OUTDIR/, so nothing is overwritten."
        break
    fi
done

(( DRY_RUN )) || mkdir -p "$OUTDIR"

size_of() { stat -c %s -- "$1" 2>/dev/null || echo 0; }
human()   {
    awk -v b="${1:-0}" 'BEGIN {
        if (b < 1024) printf "%d B", b
        else if (b < 1048576) printf "%.0f KB", b / 1024
        else printf "%.1f MB", b / 1048576
    }'
}

resized=0
skipped=0
failed=0
bytes_before=0
bytes_after=0

for file in "${files[@]}"; do
    out="$OUTDIR/$file"
    if [[ -e "$out" ]] && (( FORCE == 0 )); then
        note "Skipping $file (already in $OUTDIR/, use --force to redo)"
        skipped=$(( skipped + 1 ))
        continue
    fi

    geometry="${PERCENT}%"
    [[ -n "$MAX_WIDTH" ]] && geometry="${MAX_WIDTH}x>"

    args=("$file" -resize "$geometry")
    # -strip drops EXIF and the colour profile, which is usually most of what
    # makes a shrunken photo heavier than expected.
    (( STRIP )) && args+=(-strip)
    case "${file,,}" in
        *.jpg|*.jpeg|*.webp) args+=(-quality "$QUALITY") ;;
    esac
    args+=("$out")

    note "Resizing $file -> $out"
    if (( DRY_RUN )); then
        note "  would run: ${IM[*]} ${args[*]}"
        continue
    fi

    if "${IM[@]}" "${args[@]}" 2> /tmp/resized-photo.err; then
        resized=$(( resized + 1 ))
        bytes_before=$(( bytes_before + $(size_of "$file") ))
        bytes_after=$(( bytes_after + $(size_of "$out") ))
        ok "OK: $file ($(human "$(size_of "$file")") -> $(human "$(size_of "$out")"))"
    else
        warn "Failed: $file"
        sed -n '1,3p' /tmp/resized-photo.err | sed 's/^/  /' >&2 || true
        rm -f -- "$out"
        failed=$(( failed + 1 ))
    fi
done
rm -f /tmp/resized-photo.err

note ""
if (( DRY_RUN )); then
    ok "Dry run finished: nothing was written."
    exit 0
fi

if (( resized > 0 )); then
    saved=$(awk -v a="$bytes_before" -v b="$bytes_after" 'BEGIN { if (a > 0) printf "%.0f", (1 - b / a) * 100; else print 0 }')
    note "Total: $(human "$bytes_before") -> $(human "$bytes_after") (${saved}% smaller)"
fi
note "Resized: $resized · Skipped: $skipped · Failed: $failed"

if (( failed > 0 )); then
    exit 1
fi
ok "Done in ${SECONDS}s."
