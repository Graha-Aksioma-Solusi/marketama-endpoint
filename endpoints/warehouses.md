# 15. List Warehouses (Depo)

**GET** `/api/v1/fns/master/warehouses`

Izin kunci: `master.warehouses`. Kunci terbatas Depo hanya melihat Depo tersebut.

## Kolom (16)

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID Depo (dipakai di `warehouse_id` endpoint lain) |
| 2 | `code` | teks | Kode Depo |
| 3 | `name` | teks | Nama Depo |
| 4 | `location_long` | desimal / null | Longitude |
| 5 | `location_lat` | desimal / null | Latitude |
| 6 | `photo` | teks / null | Path foto Depo |
| 7 | `province_id` | angka / null | ID provinsi ([wilayah](wilayah.md)), dicocokkan dari nama wilayah Depo |
| 8 | `city_id` | angka / null | ID kota/kabupaten |
| 9 | `district_id` | angka / null | ID kecamatan |
| 10 | `village_id` | angka / null | ID kelurahan/desa |
| 11 | `address` | teks / null | Alamat |
| 12 | `project_id` | angka / null | ID project |
| 13 | `minimum_sku` | angka / null | Minimal SKU |
| 14 | `multiple_area_sales` | `1` / `0` | `1` = sales boleh punya lebih dari satu area |
| 15 | `created_at` | waktu WIB / null | Sama dengan `updated_at` (Enesis hanya mencatat waktu ubah) |
| 16 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir |

Sumber data: `mk_depo`, tabel wilayah.

## Contoh

```json
"columns": ["id", "code", "name", "location_long", "location_lat", "photo", "province_id", "city_id", "district_id", "village_id", "address", "project_id", "minimum_sku", "multiple_area_sales", "created_at", "updated_at"],
"rows": [
  [1, "D1", "Depo Cakung", "106.93", "-6.18", null, 11, 160, 2001, 30001, "Jl. Contoh No. 1", 3, 5, 1, "2026-03-01 11:59:29", "2026-03-01 11:59:29"]
]
```
