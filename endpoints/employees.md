# 3. List Employees (karyawan)

**GET** `/api/v1/fns/master/employees`

Izin kunci: `master.employees`. Kolom gaji/tunjangan butuh izin `gaji`.

Berisi **semua karyawan** Enesis (motoris/sales, koordinator, supervisor, dan lainnya), aktif maupun tidak aktif. Saring
sendiri dengan `active` bila hanya perlu yang aktif.

## Kolom (24)

Urutan sama dengan Report API Marketama.

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID karyawan (sama dengan ID Marketama untuk karyawan hasil tarikan Marketama) |
| 2 | `fullname` | teks | Nama lengkap |
| 3 | `area_id` | angka / null | Area aktif sales. Bila lebih dari satu, area dengan ID terkecil (lihat `multiarea`) |
| 4 | `warehouse_id` | angka / null | Depo **hari ini**. Supervisor tidak punya Depo (null). Karyawan keluar: Depo terakhir |
| 5 | `employee_category_id` | angka / null | ID kategori karyawan, lihat [Kategori](#kategori-employee_category_id) |
| 6 | `koordinator_id` | angka / null | ID koordinator motoris hari ini; motoris yang sudah keluar: koordinator terakhirnya. Null untuk selain motoris |
| 7 | `email` | teks / null | Email |
| 8 | `phone` | teks / null | Nomor HP |
| 9 | `employment_start_date` | tanggal / null | Tanggal mulai bekerja |
| 10 | `employment_end_date` | tanggal / null | Tanggal selesai bekerja (karyawan keluar) |
| 11 | `basic_salary` | uang / null | Gaji pokok (izin gaji) |
| 12 | `fuel_and_meal_allowance` | uang / null | Tunjangan BBM + makan (izin gaji) |
| 13 | `motor_rent` | uang / null | Sewa motor (izin gaji) |
| 14 | `internet_data_allowance` | uang / null | Tunjangan internet (izin gaji) |
| 15 | `position_allowance` | uang / null | Tunjangan jabatan (izin gaji) |
| 16 | `confirmed` | null | Selalu null (alur konfirmasi Marketama tidak ada di Enesis) |
| 17 | `user_confirm` | null | Selalu null |
| 18 | `status` | null | Selalu null |
| 19 | `active` | `1` / `0` | `1` = aktif dan sudah mulai bekerja; `0` = tidak aktif (keluar) atau belum mulai |
| 20 | `multiarea` | `1` / `0` | `1` = punya lebih dari satu area aktif |
| 21 | `confirm_date` | null | Selalu null |
| 22 | `created_at` | waktu WIB / null | Waktu data karyawan pertama tercatat di Enesis (data lama: perkiraan terbaik, bisa null)¹ |
| 23 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir: data karyawan, Depo, koordinator, atau area salesnya¹ |
| 24 | `polygon_updated_at` | waktu WIB / null | Waktu perubahan terakhir batas (poligon) area aktif karyawan |

¹ Bila database Enesis belum memasang migrasi 0052, `created_at` = waktu tarik pertama dari Marketama (atau waktu ubah
terakhir bila kosong) dan `updated_at` = waktu ubah data karyawan saja: pindah Depo, ganti koordinator, dan perubahan
area belum memajukannya. Lihat [Sinkron bertahap](../README.md#sinkron-bertahap-hanya-data-yang-berubah).

Sumber data: `mk_karyawan` (nama, kontak, tanggal kerja, gaji), view `karyawan_kini` (Depo, koordinator, dan status
aktif hari ini), `mk_karyawan_area` + `mk_area` (area aktif dan poligon), `kategori_karyawan` (ID kategori Marketama).

Data pribadi lain (NIK, alamat, rekening bank, BPJS, kontak darurat) **tidak** tersedia lewat API.

## Kategori (`employee_category_id`)

Memakai **ID kategori Marketama** bila ada, supaya sama dengan data Marketama:

| ID | Kategori |
|---|---|
| 1 | Koordinator Default |
| 2 | Sales Default (motoris) |
| 3 | Supervisor Nasional Default |
| 4 | Supervisor |
| 37 | Principal |
| 38 | Auditor |

Cara menentukan:

1. Jabatan karyawan sama dengan nama kategori (tanpa kata "Default") → ID kategori itu. Mis. jabatan "Principal" → 37,
   supervisor berjabatan "Supervisor" → 4.
2. Selain itu menurut jenis karyawan: motoris → 2, koordinator → 1, supervisor → 3.
3. Kategori yang hanya ada di Enesis (tanpa padanan Marketama) → ID kategori Enesis.
4. Tidak cocok sama sekali (mis. jabatan buatan sendiri yang tidak ada di daftar kategori) → `null`.

Daftar di atas mengikuti data kategori di Enesis dan bisa bertambah.

## Contoh

Data di bawah rekaan.

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=2"
```

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "limit": 2,
    "filters": [],
    "columns": ["id", "fullname", "area_id", "warehouse_id", "employee_category_id", "koordinator_id", "email", "phone", "employment_start_date", "employment_end_date", "basic_salary", "fuel_and_meal_allowance", "motor_rent", "internet_data_allowance", "position_allowance", "confirmed", "user_confirm", "status", "active", "multiarea", "confirm_date", "created_at", "updated_at", "polygon_updated_at"],
    "rows": [
      [5, "Nama Koordinator", null, 1, 1, null, "koordinator@contoh.test", "081100000001", "2026-03-02", null, "5500000.000", "800000.000", "350000.000", "200000.000", "500000.000", null, null, null, 1, 0, null, "2026-03-10 09:30:00", "2026-03-11 08:00:00", null],
      [6, "Nama Motoris", 10, 1, 2, 5, null, null, "2026-03-02", null, "4500000.000", null, null, null, null, null, null, null, 1, 1, null, "2026-03-10 09:30:00", "2026-03-13 07:00:00", "2026-03-02 11:00:00"]
    ],
    "prev": null,
    "next": "https://<domain-enesis>/api/v1/fns/master/employees?limit=2&after=6"
  }
}
```

Dengan kunci **tanpa izin gaji**, kolom 11–15 bernilai `null`.

### Hanya karyawan aktif

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"active","o":"=","v":1}]'
```

### Motoris aktif satu Depo

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"warehouse_id","o":"=","v":1,"l":"AND"},{"c":"employee_category_id","o":"=","v":2,"l":"AND"},{"c":"active","o":"=","v":1}]'
```

### Tim satu koordinator

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"koordinator_id","o":"=","v":5,"l":"AND"},{"c":"active","o":"=","v":1}]'
```

### Karyawan yang keluar bulan ini

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"employment_end_date","o":">=","v":"2026-12-01","l":"AND"},{"c":"employment_end_date","o":"<=","v":"2026-12-31"}]'
```

### Yang berubah sejak pengambilan terakhir

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"updated_at","o":">=","v":"2026-12-11 00:00:00"}]'
```

### Cari nama

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/employees" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"fullname","o":"LIKE","v":"%agus%"}]'
```
