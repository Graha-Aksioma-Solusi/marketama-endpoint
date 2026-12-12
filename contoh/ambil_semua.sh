#!/usr/bin/env bash
# Ambil semua halaman satu endpoint Report API Enesis ke satu berkas CSV.
#
#   export ENESIS_URL="https://<domain-enesis>"
#   export ENESIS_API_KEY="..."            # jangan ditulis di berkas ini
#   ./ambil_semua.sh master/employees karyawan.csv ['[{"c":"active","o":"=","v":1}]']
#
# Butuh: curl, jq. Kunci dikirim lewat header Authorization (tidak ikut ke URL next).
set -euo pipefail

endpoint="${1:?pakai: ambil_semua.sh <endpoint> <berkas.csv> [filter-json]}"
keluar="${2:?pakai: ambil_semua.sh <endpoint> <berkas.csv> [filter-json]}"
filter="${3:-}"
: "${ENESIS_URL:?set ENESIS_URL}"
: "${ENESIS_API_KEY:?set ENESIS_API_KEY}"

url="${ENESIS_URL%/}/api/v1/fns/${endpoint}?limit=1000"
if [ -n "$filter" ]; then
  url="${url}&filter=$(jq -rn --arg f "$filter" '$f|@uri')"
fi

tmp="$(mktemp)"
hdr="$(mktemp)"
trap 'rm -f "$tmp" "$hdr"' EXIT
halaman=0
baris=0
: > "$keluar"

while [ -n "$url" ] && [ "$url" != "null" ]; do
  kode="$(curl -sS -o "$tmp" -D "$hdr" -w '%{http_code}' -H "Authorization: Bearer ${ENESIS_API_KEY}" "$url")"
  if [ "$kode" = "429" ]; then
    tunggu="$(awk -F': *' 'tolower($1)=="retry-after"{gsub(/\r/,"",$2); print $2}' "$hdr" | tail -n1)"
    case "$tunggu" in ''|*[!0-9]*) tunggu=60 ;; esac
    echo "Terlalu banyak permintaan, tunggu ${tunggu} detik..." >&2
    sleep "$tunggu"
    continue
  fi
  if [ "$kode" != "200" ]; then
    echo "Galat HTTP $kode: $(jq -r '.message // empty' "$tmp" 2>/dev/null || cat "$tmp")" >&2
    exit 1
  fi
  if [ "$halaman" -eq 0 ]; then
    jq -r '.data.columns | @csv' "$tmp" >> "$keluar"
  fi
  jq -r '.data.rows[] | @csv' "$tmp" >> "$keluar"
  baris=$((baris + $(jq '.data.rows | length' "$tmp")))
  halaman=$((halaman + 1))
  url="$(jq -r '.data.next' "$tmp")"
done

echo "Selesai: $baris baris, $halaman halaman → $keluar"
