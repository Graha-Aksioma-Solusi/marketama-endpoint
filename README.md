# Report API Enesis

Dokumentasi pemakaian **Report API Enesis**: API baca-saja untuk end user / manajemen Enesis yang ingin mengambil data
Enesis ke aplikasi lain (Excel/Power BI, Google Sheets, skrip, sistem internal) tanpa membuka halaman web.

Bentuk API sengaja **sama dengan Report API Marketama** (parameter, filter, paginasi, format respons), jadi klien yang
sudah membaca API Marketama cukup mengganti alamat dan kuncinya.

> Status: **17 endpoint**, sama dengan daftar endpoint Report API Marketama (lihat [Daftar endpoint](#daftar-endpoint);
> endpoint pertama `master/employees` dari issue
> [Graha-Aksioma-Solusi/enesis#237](https://github.com/Graha-Aksioma-Solusi/enesis/issues/237)).
> Implementasinya layanan terpisah [Graha-Aksioma-Solusi/enesis-api](https://github.com/Graha-Aksioma-Solusi/enesis-api):
> membaca database PostgreSQL Enesis (hanya baca), kunci API dan batas permintaan disimpan di Redis.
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

API dilayani oleh layanan **enesis-api**, di bawah prefix `/api/v1/fns/`:

```
https://<domain-enesis>/api/v1/fns/
```

Ganti `<domain-enesis>` dengan alamat yang diberikan pengelola Enesis bersama kunci API. Alamat ini bisa sama dengan
domain web Enesis (bila `/api/v1/fns/` diteruskan ke enesis-api oleh reverse proxy) atau domain/port tersendiri. Di luar
jaringan lokal selalu pakai HTTPS.

## Mendapatkan kunci API

Kunci API **dibuat oleh pengelola server enesis-api** (bukan dari akun web Enesis). Minta kunci ke pengelola Enesis dengan
menyebutkan:

1. **Nama pemakai** kunci (mis. "Manajemen - Laporan Bulanan"), supaya pemakaian bisa dilacak dan kuncinya bisa dicabut
   sendiri-sendiri.
2. **Endpoint yang dibutuhkan** (semua, atau mis. hanya `transactions.sales`); daftar izinnya ada di
   [Daftar endpoint](#daftar-endpoint).
3. **Perlu data gaji atau tidak.** Kolom gaji pokok dan tunjangan (endpoint employees) hanya terisi untuk kunci yang
   dibuat dengan izin gaji.
4. **Semua Depo atau Depo tertentu saja.** Kunci terbatas Depo hanya melihat data Depo tersebut; data acuan (wilayah,
   produk, tipe/kategori outlet) tetap terlihat utuh.

Kunci berbentuk `enk_` diikuti 64 karakter heksadesimal (`0`–`9`, `a`–`f`). Kunci **hanya ditampilkan sekali** saat
dibuat; enesis-api hanya menyimpan sidik SHA-256-nya, jadi kunci yang hilang tidak bisa dilihat lagi: minta kunci baru,
lalu kunci lama dicabut.

Kunci API ini **bukan** `APP_KEY` di `.env` Enesis. `APP_KEY` adalah kunci enkripsi data sensitif karyawan yang wajib
sama dengan aplikasi Laravel; jangan diubah atau dibagikan.

Untuk pengelola: kunci dikelola lewat perintah `reportapi` di server enesis-api (dari folder rilisnya, dengan pengaturan
database dan Redis yang sama dengan layanan yang berjalan, mis. `.env` di folder itu atau `REPORT_API_ENV_FILE=…`):

```bash
./bin/reportapi kunci buat --nama="Manajemen - Laporan Bulanan" --gaji   # semua endpoint, semua Depo, dengan gaji
./bin/reportapi kunci buat --nama="Area Manager Jabar" --depo=3,7        # tanpa gaji, hanya Depo 3 dan 7
./bin/reportapi kunci buat --nama="HR" --endpoint=master.employees       # hanya endpoint tertentu
./bin/reportapi kunci buat --nama="Sales" --endpoint=transactions.sales,transactions.sale_details   # beberapa endpoint
./bin/reportapi kunci daftar                                             # semua kunci: awalan, izin, terakhir dipakai
./bin/reportapi kunci cabut 4                                            # cabut kunci #4 (langsung ditolak)
```

- **Buat**: kunci tampil sekali di layar; salin dan serahkan lewat saluran yang aman.
- **Daftar**: pemakai, awalan kunci (`enk_xxxxxxxx…`), endpoint, data gaji, Depo, status, terakhir dipakai, pembuat.
- **Cabut**: kunci langsung ditolak (401) dan tidak bisa diaktifkan lagi; buat kunci baru bila masih dibutuhkan.

Kunci tersimpan di Redis, bukan di database Enesis. Bila data Redis hilang, semua kunci harus dibuat ulang.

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
| Desimal (koordinat, kuantitas) | string tanpa nol di belakang | `"106.9289383"`, `"6.5"` |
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
| 404 | `Not Found` | Alamat endpoint salah |
| 405 | `Method Not Allowed` | Selain `GET`/`HEAD` |
| 429 | `Too Many Requests` | Melewati batas permintaan per menit per kunci (bawaan 120); tunggu sesuai header `Retry-After` |
| 500 | `Internal Server Error` | Galat server; coba lagi, laporkan bila berulang |

Setiap respons endpoint (setelah kunci diterima) membawa header `X-RateLimit-Limit` (batas per menit) dan
`X-RateLimit-Remaining` (sisa di menit berjalan). Batas dihitung per menit kalender dan berlaku untuk kunci itu di semua
server enesis-api.

```json
{"code": 400, "message": "Invalid parameters, limit must be an integer", "data": null}
```

Contoh pesan 400:

- `Invalid parameters, limit must be an integer`
- `Invalid parameters, limit must be between 1 and 8192`
- `Invalid parameters, after must be an integer`
- `Invalid parameters, filter must be a JSON array of filter objects`
- `Invalid parameters, filter 0: c is required`
- `Invalid parameters, filter 0: o is required`
- `Invalid parameters, filter 0: v is required`
- `Invalid parameters, filter 0: invalid operator "~"`
- `Invalid parameters, filter 0: l must be AND or OR`
- `Invalid parameters, unknown column "nama"`
- `Invalid parameters, value for id must be an integer`
- `Invalid parameters, value for basic_salary must be a number`
- `Invalid parameters, value for fullname must be a string`
- `Invalid parameters, value for date_trans must be a date (YYYY-MM-DD)`
- `Invalid parameters, value for updated_at must be a date or time (YYYY-MM-DD or YYYY-MM-DD HH:MM:SS)`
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
- Kolom angka (ID, flag) menerima angka atau teks angka (`1` atau `"1"`); kolom uang dan desimal menerima angka atau teks
  angka (`5000000` atau `"5000000.50"`) dan dibandingkan sebagai angka. `LIKE` boleh dipakai pada kolom apa saja (nilainya
  dibandingkan sebagai teks, mis. `area_id LIKE "1%"`).
- Kolom **tanggal** (`date_trans`, `date_checkin`, `employment_start_date`, …) dibandingkan sebagai tanggal; nilainya
  wajib `YYYY-MM-DD` (mis. `"2026-03-01"`, bukan `"2026-3-1"` atau `"01-03-2026"`).
- Kolom **waktu** (`datetime_trans`, `datetime_checkin`, `created_at`, `updated_at`, …) dibandingkan sebagai waktu,
  dalam WIB; nilainya `YYYY-MM-DD HH:MM:SS`, `YYYY-MM-DD HH:MM`, atau tanggal saja `YYYY-MM-DD`. Tanggal saja berarti
  **satu hari penuh** (00:00–24:00 WIB), sama seperti kolom tanggal:

  | Filter | Arti |
  |---|---|
  | `updated_at >= "2026-03-01"` | sejak 1 Maret 00:00 WIB |
  | `updated_at > "2026-03-01"` | sejak 2 Maret 00:00 WIB |
  | `updated_at <= "2026-03-31"` | sampai akhir 31 Maret (31 Maret ikut seluruhnya) |
  | `updated_at < "2026-03-31"` | sebelum 31 Maret 00:00 WIB |
  | `updated_at = "2026-03-01"` | sepanjang 1 Maret |
  | `updated_at >= "2026-03-01 08:30:00"` | sejak 1 Maret 08:30:00 WIB |

  Nilai yang bukan tanggal/waktu ditolak dengan 400. `LIKE` tetap mencocokkan teks yang tampil di respons,
  mis. `datetime_trans LIKE "2026-03%"`.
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

Endpoint transaksi (checkin, sales, sale_details) hanya bertambah: ambil baris baru dengan `after` = `id` terbesar yang
sudah Anda simpan. Penjualan yang dibatalkan setelah Anda ambil akan hilang dari endpoint sales, jadi cocokkan ulang
beberapa hari terakhir dengan filter `date_trans` secara berkala. Endpoint master yang punya `updated_at` (outlets,
areas, products, distributors, warehouses, employees) memakai pola di bawah; data acuan tanpa `updated_at` (wilayah,
tipe/kategori outlet) cukup diambil ulang seluruhnya.

Untuk karyawan, kolom `updated_at` maju setiap kali data karyawan berubah. Untuk karyawan, ini termasuk pindah Depo, ganti koordinator,
dan perubahan area sales, **asalkan database Enesis sudah memasang migrasi 0052** (kolom `dibuat_pada`/`diperbarui_pada`
beserta triggernya). Sebelum itu, `updated_at` diambil dari waktu ubah data karyawan saja, sehingga pindah Depo, ganti
koordinator, atau perubahan area **tidak** memajukannya; selama itu ambil ulang semua data secara berkala (mis. harian).
Tanyakan ke pengelola Enesis bila ragu. Pola sinkron:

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

Semua endpoint `GET`, di bawah `/api/v1/fns/`. Nomor dan nama kolom mengikuti dokumentasi Report API Marketama.

| # | Endpoint | Isi | Izin kunci | Kolom | Depo |
|---|---|---|---|---|---|
| 1 | [`master/outlets`](endpoints/outlets.md#1-list-outlets) | Outlet | `master.outlets` | 31 | Depo area outlet |
| 2 | [`master/areas`](endpoints/areas.md) | Area | `master.areas` | 13 | Depo area |
| 3 | [`master/employees`](endpoints/employees.md) | Karyawan | `master.employees` | 24 | Depo hari ini |
| 4 | [`master/products/brand`](endpoints/products.md#4-list-product-brands) | Merk produk | `master.products.brand` | 5 | acuan |
| 5 | [`master/products/category`](endpoints/products.md#5-list-product-categories) | Kategori produk | `master.products.category` | 5 | acuan |
| 6 | [`master/products/sku`](endpoints/products.md#6-list-product-skus) | Produk | `master.products.sku` | 17 | acuan |
| 7 | [`master/distributors`](endpoints/distributors.md) | Distributor | `master.distributors` | 17 | Depo yang dilayani |
| 8 | [`master/provinces`](endpoints/wilayah.md) | Provinsi | `master.provinces` | 3 | acuan |
| 9 | [`master/cities`](endpoints/wilayah.md) | Kota/kabupaten | `master.cities` | 4 | acuan |
| 10 | [`master/districts`](endpoints/wilayah.md) | Kecamatan | `master.districts` | 5 | acuan |
| 11 | [`master/villages`](endpoints/wilayah.md) | Kelurahan/desa | `master.villages` | 6 | acuan |
| 12 | [`transactions/checkin`](endpoints/checkin.md) | Kunjungan outlet | `transactions.checkin` | 16 | Depo kunjungan |
| 13 | [`transactions/sales`](endpoints/sales.md#13-list-sales) | Penjualan (nota) | `transactions.sales` | 17 | Depo penjualan |
| 14 | [`transactions/sale_details`](endpoints/sales.md#14-list-sale-details) | Detail penjualan | `transactions.sale_details` | 20 | Depo penjualan |
| 15 | [`master/warehouses`](endpoints/warehouses.md) | Depo | `master.warehouses` | 16 | Depo itu sendiri |
| 16 | [`master/outlets/type`](endpoints/outlets.md#16-list-outlet-types-tipe-outlet) | Tipe outlet | `master.outlets.type` | 3 | acuan |
| 17 | [`master/outlets/category`](endpoints/outlets.md#17-list-outlet-categories-kategori-outlet) | Kategori outlet | `master.outlets.category` | 3 | acuan |

"acuan" = data acuan tanpa Depo: terbuka utuh untuk kunci terbatas Depo.

ID wilayah (provinsi, kota, kecamatan, kelurahan), tipe outlet, kategori outlet, dan kategori karyawan memakai **ID
Marketama**. ID lain (outlet, area, Depo, karyawan, produk, transaksi) adalah ID Enesis; untuk data hasil tarikan
Marketama nilainya umumnya sama dengan ID Marketama.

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
| Kunci | dari Marketama | dari pengelola enesis-api (`enk_…`) |
| Data gaji | selalu ada | hanya untuk kunci dengan izin gaji, selain itu `null` |
| `confirmed`, `user_confirm`, `status`, `confirm_date` (employees) | terisi | selalu `null` (alur konfirmasi Marketama tidak ada di Enesis) |
| Kolom tanpa padanan di Enesis | terisi | selalu `null`: outlets `outlet_category_id`, `oss_status*`, `audit_status`; areas `price_used`, `info`; sku `sale_discount`; ringkasan transaksi distributor; sale_details `purchase_detail_id` (rincian di halaman tiap endpoint) |
| Penjualan dibatalkan | (tidak dijelaskan) | tidak ikut di sales dan sale_details |
| Urutan `AND`/`OR` | tidak dijelaskan | `AND` lebih dulu |
| `LIKE` | (MySQL, umumnya tidak peka huruf) | tidak peka huruf besar/kecil |
| Waktu | tidak dijelaskan | WIB |
| Batas permintaan | tidak dijelaskan | 120 per menit per kunci, bisa diatur pengelola (429 + `Retry-After`) |
| Endpoint | 17 | 17 (sama) |

## Keamanan

- Perlakukan kunci seperti password: jangan ditulis di repo, spreadsheet bersama, atau chat grup. Simpan di variabel
  lingkungan atau pengelola rahasia aplikasi Anda.
- Satu kunci per pemakai/aplikasi, supaya bisa dicabut tanpa mengganggu yang lain.
- Data yang diambil memuat data pribadi (email dan nomor HP karyawan, kontak outlet) dan, untuk kunci dengan izin gaji,
  gaji. Simpan hasilnya di
  tempat yang aksesnya terbatas.
- Kunci bocor atau tidak dipakai lagi: minta pengelola mencabutnya (`reportapi kunci cabut <id>`).
- enesis-api hanya membaca database Enesis (koneksi hanya-baca); API ini tidak bisa mengubah data apa pun.
