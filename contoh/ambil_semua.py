#!/usr/bin/env python3
"""Ambil semua halaman satu endpoint Report API Enesis ke satu berkas CSV (Python 3, tanpa pustaka tambahan).

    export ENESIS_URL="https://<domain-enesis>"
    export ENESIS_API_KEY="..."            # jangan ditulis di berkas ini
    python3 ambil_semua.py master/employees karyawan.csv ['[{"c":"active","o":"=","v":1}]']

Kunci dikirim lewat header Authorization (tidak ikut ke URL next).
"""
import csv
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request


def ambil(url, kunci):
    while True:
        req = urllib.request.Request(url, headers={"Authorization": "Bearer " + kunci, "Accept": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=120) as res:
                return json.load(res)
        except urllib.error.HTTPError as e:
            if e.code == 429:
                tunggu = int(e.headers.get("Retry-After", "60"))
                print(f"Terlalu banyak permintaan, tunggu {tunggu} detik...", file=sys.stderr)
                time.sleep(tunggu)
                continue
            try:
                pesan = json.load(e).get("message")
            except Exception:
                pesan = e.reason
            sys.exit(f"Galat HTTP {e.code}: {pesan}")


def main():
    if len(sys.argv) < 3:
        sys.exit("pakai: ambil_semua.py <endpoint> <berkas.csv> [filter-json]")
    endpoint, keluar = sys.argv[1], sys.argv[2]
    filter_json = sys.argv[3] if len(sys.argv) > 3 else ""
    dasar = os.environ.get("ENESIS_URL", "").rstrip("/")
    kunci = os.environ.get("ENESIS_API_KEY", "")
    if not dasar or not kunci:
        sys.exit("set ENESIS_URL dan ENESIS_API_KEY")

    q = {"limit": "1000"}
    if filter_json:
        json.loads(filter_json)  # periksa dulu supaya galat ketik terlihat di sini
        q["filter"] = filter_json
    url = f"{dasar}/api/v1/fns/{endpoint}?{urllib.parse.urlencode(q)}"

    baris = halaman = 0
    with open(keluar, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        while url:
            data = ambil(url, kunci)["data"]
            if halaman == 0:
                w.writerow(data["columns"])
            w.writerows(data["rows"])
            baris += len(data["rows"])
            halaman += 1
            url = data["next"]
    print(f"Selesai: {baris} baris, {halaman} halaman -> {keluar}")


if __name__ == "__main__":
    main()
