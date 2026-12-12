# Report API Enesis

Dokumentasi pemakaian **Report API Enesis**: API baca-saja untuk end user / manajemen Enesis yang ingin mengambil data
Enesis ke aplikasi lain (Excel/Power BI, Google Sheets, skrip, sistem internal) tanpa membuka halaman web.

Bentuk API sengaja **sama dengan Report API Marketama** (parameter, filter, paginasi, format respons), jadi klien yang
sudah membaca API Marketama cukup mengganti alamat dan kuncinya.

> Status: endpoint pertama `GET /api/v1/fns/master/employees` (issue
> [Graha-Aksioma-Solusi/enesis#237](https://github.com/Graha-Aksioma-Solusi/enesis/issues/237)). Endpoint lain menyusul.
> Semua contoh di repo ini memakai `YOUR_API_KEY` dan data rekaan; jangan pernah menyimpan kunci asli di repo ini.

## Daftar isi

- [Alamat (base URL)](#alamat-base-url)
- [Mendapatkan kunci API](#mendapatkan-kunci-api)
- [Autentikasi](#autentikasi)
- [Parameter umum](#parameter-umum)
- [Format respons](#format-respons)
- [Galat](#galat)
- [Filter](#filter)
- [Paginasi](#paginasi)
- [Sinkron bertahap (hanya data yang berubah)](#sinkron-bertahap-hanya-data-yang-berubah)
- [Daftar endpoint](#daftar-endpoint)
- [Contoh klien](#contoh-klien)
- [Perbedaan dengan Report API Marketama](#perbedaan-dengan-report-api-marketama)
- [Keamanan](#keamanan)

## Alamat (base URL)

API ada di domain aplikasi Enesis yang sama, di bawah prefix `/api/v1/fns/`:

```
https://<domain-enesis>/api/v1/fns/
```

Ganti `<domain-enesis>` dengan domain Enesis yang dipakai sehari-hari (yang sama dengan alamat login web). Hanya HTTPS.

## Mendapatkan kunci API

Kunci API **dibuat oleh root** Enesis (Super Admin dan Admin pun tidak bisa). Minta kunci ke pengelola Enesis dengan
menyebutkan:

1. **Nama pemakai** kunci (mis. "Manajemen - Laporan Bulanan"), supaya pemakaian bisa dilacak dan kuncinya bisa dicabut
   sendiri-sendiri.
2. **Perlu data gaji atau tidak.** Kolom gaji pokok dan tunjangan hanya terisi untuk kunci yang dibuat dengan izin gaji.
3. **Semua Depo atau Depo tertentu saja.**

Kunci berbentuk `enk_` diikuti 40 huruf/angka. Kunci **hanya ditampilkan sekali** saat dibuat; Enesis hanya menyimpan
sidiknya, jadi kunci yang hilang tidak bisa dilihat lagi: minta kunci baru, lalu kunci lama dicabut.

Kunci API ini **bukan** `APP_KEY` di `.env` Enesis. `APP_KEY` adalah kunci enkripsi data sensitif karyawan yang wajib
sama dengan aplikasi Laravel; jangan diubah atau dibagikan.

Untuk pengelola (root), ada dua cara:

**1. Menu web** (dianjurkan): login sebagai root → sidebar **Sistem → Kunci Report API**.

- **Buat Kunci**: isi nama pemakai, pilih endpoint, centang *Sertakan data gaji* bila perlu, lalu *Semua Depo* atau pilih
  Depo tertentu. Kunci tampil sekali di layar dengan tombol *Salin*; setelah jendela ditutup kunci tidak bisa dilihat lagi.
- **Daftar kunci**: pemakai, awalan kunci (`enk_xxxxxxxx…`), endpoint, data gaji, Depo, status, terakhir dipakai, pembuat.
- **Cabut**: kunci langsung ditolak (401) dan tidak bisa diaktifkan lagi; buat kunci baru bila masih dibutuhkan.

**2. Konsol server** (dari folder rilis, sebagai user aplikasi):

```bash
cd /opt/enesis/current && sudo -u enesis ./enesis api:kunci buat --nama="Manajemen" --gaji
```

Opsi lain:

```bash
enesis api:kunci buat --nama="Manajemen - Laporan Bulanan" --gaji     # semua endpoint, semua Depo, dengan gaji
enesis api:kunci buat --nama="Area Manager Jabar" --depo=3,7          # tanpa gaji, hanya Depo 3 dan 7
enesis api:kunci daftar                                               # semua kunci: awalan, izin, terakhir dipakai
enesis api:kunci cabut 4                                              # cabut kunci #4 (langsung ditolak)
```

## Autentikasi

Kirim kunci dengan salah satu cara:

1. **Header** (dianjurkan): `Authorization: Bearer YOUR_API_KEY`
2. **Query string**: `?key=YOUR_API_KEY`

Bila keduanya dikirim, kunci di query string yang dipakai (sama dengan Marketama). Kunci di query string ikut tersalin ke
link `next`/`prev` dan bisa tercatat di log proxy/browser, jadi pakai header bila bisa.

```bash
curl -H "Authorization: Bearer YOUR_API_KEY" \
  "https://<domain-enesis>/api/v1/fns/master/employees"
```

## Parameter umum

| Parameter | Tipe | Bawaan | Keterangan |
|---|---|---|---|
| `key` | string | - | Kunci API (tidak perlu bila memakai header `Authorization`) |
| `limit` | integer | `50` | Jumlah baris per halaman, `1`–`8192` |
| `after` | integer | - | Kursor: `id` baris terakhir halaman sebelumnya |
| `filter` | string (JSON) | `[]` | Array objek filter, lihat [Filter](#filter) |

Baris selalu urut `id` naik.

## Format respons

HTTP 200:

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "limit": 50,
    "filters": [],
    "columns": ["id", "fullname", "..."],
    "rows": [
      [1, "Nama Contoh", "..."]
    ],
    "prev": null,
    "next": "https://<domain-enesis>/api/v1/fns/master/employees?limit=50&after=50"
  }
}
```

| Field | Keterangan |
|---|---|
| `limit` | Nilai `limit` yang dipakai |
| `filters` | Filter yang diterapkan (array kosong bila tidak ada) |
| `columns` | Nama kolom (baris judul) |
| `rows` | Array baris; tiap baris array nilai dengan urutan `columns` |
| `prev` | Link halaman pertama (hanya ada bila `after` dipakai) |
| `next` | Link halaman berikutnya; `null` bila sudah habis |

Tipe nilai:

| Jenis | Bentuk | Contoh |
|---|---|---|
| ID dan flag | angka JSON | `12`, `1`, `0` |
| Uang | string 3 desimal | `"5500000.000"` |
| Tanggal | string `YYYY-MM-DD` | `"2026-03-02"` |
| Waktu | string `YYYY-MM-DD HH:MM:SS`, **WIB** | `"2026-03-10 09:30:00"` |
| Kosong | `null` | `null` |

## Galat

Semua galat memakai amplop yang sama dengan `data: null`:

| HTTP | `message` | Penyebab |
|---|---|---|
| 400 | `Invalid parameters, ...` | `limit`, `after`, atau `filter` tidak sah (pesan menyebut sebabnya) |
| 401 | `Unauthorized` | Kunci tidak ada, salah, atau sudah dicabut |
| 403 | `Forbidden` | Kunci tidak punya izin untuk endpoint ini |
| 429 | `Too Many Requests` | Lebih dari 120 permintaan per menit per kunci; tunggu sesuai header `Retry-After` |
| 500 | `Internal Server Error` | Galat server; coba lagi, laporkan bila berulang |

```json
{"code": 400, "message": "Invalid parameters, limit must be an integer", "data": null}
```

Contoh pesan 400:

- `Invalid parameters, limit must be an integer`
- `Invalid parameters, limit must be between 1 and 8192`
- `Invalid parameters, after must be an integer`
- `Invalid parameters, filter must be a JSON array of filter objects`
- `Invalid parameters, filter 0: invalid operator "~"`
- `Invalid parameters, filter 0: l must be AND or OR`
- `Invalid parameters, unknown column "nama"`
- `Invalid parameters, value for id must be an integer`
- `Invalid parameters, column "basic_salary" is not allowed for this key` (kolom gaji tanpa izin gaji)

## Filter

Parameter `filter` berisi array JSON. Tiap objek:

| Field | Wajib | Keterangan |
|---|---|---|
| `c` | ya | Nama kolom (harus salah satu kolom endpoint) |
| `o` | ya | Operator: `=`, `!=`, `<`, `>`, `>=`, `<=`, `LIKE`, `IS NULL`, `IS NOT NULL` |
| `v` | ya, kecuali `IS NULL`/`IS NOT NULL` | Nilai pembanding |
| `l` | ya, kecuali objek terakhir | Penghubung ke objek berikutnya: `AND` atau `OR` |

Catatan:

- `LIKE` memakai `%` sebagai wildcard dan **tidak membedakan huruf besar/kecil** (`%riyadi%` cocok dengan "Ery Riyadi").
- Kolom angka (ID, flag) menerima angka atau teks angka (`1` atau `"1"`); kolom uang dibandingkan sebagai angka.
- Kolom tanggal/waktu dibandingkan sebagai teks dengan format yang sama, jadi `"2026-03-01"` pada `updated_at >=` berarti
  sejak 1 Maret 2026 00:00 WIB.
- **`AND` dikerjakan lebih dulu dari `OR`** (seperti SQL). `A AND B OR C` berarti `(A AND B) OR C`.

Contoh:

```
filter=[{"c":"active","o":"=","v":1}]
filter=[{"c":"fullname","o":"LIKE","v":"%agus%"}]
filter=[{"c":"warehouse_id","o":"IS NULL"}]
filter=[{"c":"employment_start_date","o":">=","v":"2026-03-01","l":"AND"},{"c":"employment_start_date","o":"<=","v":"2026-03-31"}]
```

Dengan curl, biarkan curl yang meng-encode filter:

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=100" \
  --data-urlencode 'filter=[{"c":"active","o":"=","v":1}]'
```

## Paginasi

Paginasi memakai kursor `id`:

- **Halaman pertama**: tanpa `after`.
- **Halaman berikutnya**: buka link `next` apa adanya (sudah berisi `limit`, `filter`, dan `after=<id terakhir>`).
- **Selesai** bila `next` bernilai `null`.
- `prev` selalu kembali ke halaman pertama.

Jangan memakai nomor halaman atau offset; data yang bertambah di tengah jalan tidak membuat baris terlewat/ganda karena
kursornya `id`.

Untuk mengambil semua data sekaligus, pakai `limit` besar (mis. `1000`) dan ikuti `next` sampai `null`. Lihat
[contoh klien](#contoh-klien).

## Sinkron bertahap (hanya data yang berubah)

Kolom `updated_at` maju setiap kali data berubah. Untuk karyawan, ini termasuk pindah Depo, ganti koordinator, dan
perubahan area sales. Pola sinkron:

1. Pertama kali: ambil semua halaman, simpan, catat waktu mulai pengambilan (WIB).
2. Berikutnya: ambil dengan filter `updated_at >= <waktu mulai pengambilan sebelumnya>`, timpa baris dengan `id` yang
   sama di data Anda.

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"updated_at","o":">=","v":"2026-12-01 00:00:00"}]'
```

Data karyawan tidak pernah dihapus di Enesis (karyawan keluar menjadi `active = 0`), jadi sinkron bertahap tidak perlu
menangani baris yang hilang.

## Daftar endpoint

| # | Endpoint | Isi | Status |
|---|---|---|---|
| 3 | [`GET /api/v1/fns/master/employees`](endpoints/employees.md) | Karyawan | tersedia |
| 1, 2, 4–17 | outlets, areas, products, distributors, wilayah, checkin, sales, … | | belum |

Nomor mengikuti dokumentasi Report API Marketama.

## Contoh klien

- [`contoh/ambil_semua.sh`](contoh/ambil_semua.sh): bash + `curl` + `jq`, ambil semua halaman ke satu berkas CSV.
- [`contoh/ambil_semua.py`](contoh/ambil_semua.py): Python 3 tanpa pustaka tambahan, ambil semua halaman ke CSV.

Keduanya membaca kunci dari variabel lingkungan `ENESIS_API_KEY` dan alamat dari `ENESIS_URL`:

```bash
export ENESIS_URL="https://<domain-enesis>"
export ENESIS_API_KEY="YOUR_API_KEY"
./contoh/ambil_semua.sh master/employees karyawan.csv
python3 contoh/ambil_semua.py master/employees karyawan.csv
```

## Perbedaan dengan Report API Marketama

| Hal | Marketama | Enesis |
|---|---|---|
| Alamat | `https://report-test.marketamacanvas.com/api/v1/fns/` | `https://<domain-enesis>/api/v1/fns/` |
| Kunci | dari Marketama | dari root Enesis (`enk_…`) |
| Data gaji | selalu ada | hanya untuk kunci dengan izin gaji, selain itu `null` |
| `confirmed`, `user_confirm`, `status`, `confirm_date` (employees) | terisi | selalu `null` (alur konfirmasi Marketama tidak ada di Enesis) |
| Urutan `AND`/`OR` | tidak dijelaskan | `AND` lebih dulu |
| `LIKE` | (MySQL, umumnya tidak peka huruf) | tidak peka huruf besar/kecil |
| Waktu | tidak dijelaskan | WIB |
| Batas permintaan | tidak dijelaskan | 120 per menit per kunci (429) |
| Endpoint | 17 | baru `master/employees` |

## Keamanan

- Perlakukan kunci seperti password: jangan ditulis di repo, spreadsheet bersama, atau chat grup. Simpan di variabel
  lingkungan atau pengelola rahasia aplikasi Anda.
- Satu kunci per pemakai/aplikasi, supaya bisa dicabut tanpa mengganggu yang lain.
- Data yang diambil memuat data pribadi (email, nomor HP) dan, untuk kunci dengan izin gaji, gaji. Simpan hasilnya di
  tempat yang aksesnya terbatas.
- Kunci bocor atau tidak dipakai lagi: minta root mencabutnya (`api:kunci cabut <id>`).
