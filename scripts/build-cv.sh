#!/usr/bin/env bash
# Builds cv.pdf and cv.docx from content/cv.md into the given directory
# (default: public/, so they're served at /cv.pdf and /cv.docx).
#
#   cv.pdf  – the /cv/ page printed by headless Chrome (print styles in assets/css/cv.css)
#   cv.docx – plain headings and lists via pandoc, for ATS uploads
#
# Needs: hugo, pandoc, python3, and Chrome/Chromium (or set CHROME=/path/to/browser).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="$(mkdir -p "${1:-$root/public}" && cd "${1:-$root/public}" && pwd)"
cv="$root/content/cv.md"
chrome="${CHROME:-$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)}"

# Kept inside the repo (and git-ignored): snap-packaged Hugo can't see the real /tmp.
work="$root/.cv-build"
rm -rf "$work"
mkdir -p "$work"
server_pid=""
cleanup() {
  [[ -n "$server_pid" ]] && kill "$server_pid" 2>/dev/null || true
  rm -rf "$work"
}
trap cleanup EXIT

# --- PDF ----------------------------------------------------------------------
if [[ -z "$chrome" ]]; then
  echo "Chrome/Chromium not found: skipped cv.pdf (set CHROME=/path/to/browser)" >&2
else
  port="${CV_PORT:-8765}"
  hugo --quiet --source "$root" --destination "$work/site" --baseURL "http://127.0.0.1:$port/"
  python3 -I -m http.server "$port" --bind 127.0.0.1 --directory "$work/site" >/dev/null 2>&1 &
  server_pid=$!
  for _ in $(seq 50); do
    curl -fs "http://127.0.0.1:$port/cv/" >/dev/null && break
    sleep 0.1
  done
  "$chrome" --headless=new --disable-gpu --no-pdf-header-footer \
    --user-data-dir="$work/chrome" --virtual-time-budget=10000 \
    --print-to-pdf="$out/cv.pdf" "http://127.0.0.1:$port/cv/" 2>/dev/null
  echo "Wrote $out/cv.pdf"
fi

# --- DOCX ---------------------------------------------------------------------
# The page header comes from front matter in the Hugo layout, so add it as text.
field() { sed -n "s/^$1: //p" "$cv" | head -1; }
{
  printf '# %s\n\n%s  \n%s\n\n' "$(field name)" "$(field role)" "$(field location)"
  awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} !fm' "$cv"
} > "$work/cv-docx.md"
pandoc "$work/cv-docx.md" --from markdown --to docx --output "$out/cv.docx"
echo "Wrote $out/cv.docx"
