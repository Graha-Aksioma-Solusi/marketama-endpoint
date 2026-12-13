# 1. List Outlets, 16. Outlet Types, 17. Outlet Categories

- [1. List Outlets](#1-list-outlets): `GET /api/v1/fns/master/outlets`
- [16. List Outlet Types](#16-list-outlet-types-tipe-outlet): `GET /api/v1/fns/master/outlets/type`
- [17. List Outlet Categories](#17-list-outlet-categories-kategori-outlet): `GET /api/v1/fns/master/outlets/category`

## 1. List Outlets

**GET** `/api/v1/fns/master/outlets`

Izin kunci: `master.outlets`. Kunci terbatas Depo hanya melihat outlet yang areanya termasuk Depo tersebut.

Berisi **semua outlet** Enesis (terverifikasi maupun belum). Jumlahnya besar (ratusan ribu); pakai `limit` besar dan
filter (mis. `warehouse_id`, `area_id`, `updated_at`).

### Kolom (31)

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID outlet |
| 2 | `outlet_code` | teks | Kode outlet |
| 3 | `name` | teks | Nama outlet |
| 4 | `contact_person1` | teks / null | Kontak 1 |
| 5 | `contact_person2` | teks / null | Kontak 2 |
| 6 | `phone1` | teks / null | Nomor HP 1 |
| 7 | `phone2` | teks / null | Nomor HP 2 |
| 8 | `address` | teks / null | Alamat |
| 9 | `area_id` | angka / null | ID area ([areas](areas.md)) |
| 10 | `province_id` | angka / null | ID provinsi ([wilayah](wilayah.md)), dari kelurahan outlet |
| 11 | `city_id` | angka / null | ID kota/kabupaten |
| 12 | `district_id` | angka / null | ID kecamatan |
| 13 | `village_id` | angka / null | ID kelurahan/desa |
| 14 | `location_long` | desimal / null | Longitude |
| 15 | `location_lat` | desimal / null | Latitude |
| 16 | `duplicate_outlet_id` | angka / null | Bila outlet ini tercatat sebagai duplikat/fiktif: ID outlet aslinya |
| 17 | `outlet_category_id` | null | Selalu null (status AC/NOO/RO/OOS/EC tidak disimpan per outlet di Enesis) |
| 18 | `warehouse_id` | angka / null | Depo area outlet |
| 19 | `outlet_type_id` | angka / null | ID tipe outlet ([16](#16-list-outlet-types-tipe-outlet)) |
| 20 | `total_visit_this_month` | angka | Jumlah kunjungan sejak awal bulan ini (WIB) |
| 21 | `month` | angka | Bulan berjalan (1–12) saat data diambil |
| 22 | `total_visit_this_week` | angka | Jumlah kunjungan sejak Senin minggu ini (WIB) |
| 23 | `week` | angka | Nomor minggu ISO saat data diambil |
| 24 | `ec_status` | `1` / `0` | `1` = ada penjualan effective call bulan ini |
| 25 | `oss_status` | null | Selalu null |
| 26 | `oss_status_date` | null | Selalu null |
| 27 | `oss_status_by` | null | Selalu null |
| 28 | `audit_status` | null | Selalu null |
| 29 | `last_visit` | waktu WIB / null | Waktu check-in terakhir di outlet ini |
| 30 | `created_at` | waktu WIB / null | Waktu outlet dibuat |
| 31 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir data outlet |

Kolom 20–24 dan 29 dihitung saat permintaan dan **tidak** memajukan `updated_at`.

Sumber data: `mk_outlet`, `mk_area` (Depo), `kelurahan` (wilayah), `tipe_outlet`, `outlet_duplikat`, `trx_kunjungan`,
`trx_penjualan`.

### Contoh

Data di bawah rekaan.

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/outlets" \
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
    "columns": ["id", "outlet_code", "name", "contact_person1", "contact_person2", "phone1", "phone2", "address", "area_id", "province_id", "city_id", "district_id", "village_id", "location_long", "location_lat", "duplicate_outlet_id", "outlet_category_id", "warehouse_id", "outlet_type_id", "total_visit_this_month", "month", "total_visit_this_week", "week", "ec_status", "oss_status", "oss_status_date", "oss_status_by", "audit_status", "last_visit", "created_at", "updated_at"],
    "rows": [
      [1, "OUT-1", "toko maria", "maria", null, "081100000201", null, "Jl. Contoh No. 1", 10, 11, 160, 2001, 30001, "106.9289383", "-6.1861233", null, null, 1, 3, 2, 12, 1, 50, 1, null, null, null, null, "2026-12-10 09:24:12", "2026-03-02 09:23:12", "2026-03-14 11:34:50"],
      [2, "OUT-2", "toko maria lagi", null, null, null, null, "Jl. Contoh No. 1", 10, null, null, null, null, null, null, 1, null, 1, null, 0, 12, 0, 50, 0, null, null, null, null, null, "2026-03-02 09:30:00", "2026-03-02 09:30:00"]
    ],
    "prev": null,
    "next": "https://<domain-enesis>/api/v1/fns/master/outlets?limit=2&after=2"
  }
}
```

### Outlet satu Depo yang berubah sejak tanggal tertentu

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/outlets" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"warehouse_id","o":"=","v":1,"l":"AND"},{"c":"updated_at","o":">=","v":"2026-12-01"}]'
```

### Outlet di satu kota yang belum dikunjungi bulan ini

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/outlets" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"city_id","o":"=","v":160,"l":"AND"},{"c":"total_visit_this_month","o":"=","v":0}]'
```

## 16. List Outlet Types (tipe outlet)

**GET** `/api/v1/fns/master/outlets/type`

Izin kunci: `master.outlets.type`. Data acuan: terbuka juga untuk kunci terbatas Depo. Tanpa `created_at`/`updated_at`.

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID tipe outlet Marketama (dipakai di `outlets.outlet_type_id`) |
| 2 | `code` | teks | Kode singkat, mis. `TK` |
| 3 | `name` | teks | Nama, mis. `Toko` |

```json
"columns": ["id", "code", "name"],
"rows": [[3, "TK", "Toko"], [4, "WK", "Warkop"]]
```

## 17. List Outlet Categories (kategori outlet)

**GET** `/api/v1/fns/master/outlets/category`

Izin kunci: `master.outlets.category`. Data acuan: terbuka juga untuk kunci terbatas Depo. Tanpa
`created_at`/`updated_at`.

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID kategori outlet Marketama |
| 2 | `name` | teks | Kode singkat: `AC`, `NOO`, `RO`, `OOS`, `EC` |
| 3 | `description` | teks / null | Arti kode |

```json
"columns": ["id", "name", "description"],
"rows": [[1, "AC", "Actual Call, ..."], [2, "NOO", "New Open Outlet, ..."]]
```
