# 8–11. Wilayah: Provinces, Cities, Districts, Villages

| # | Endpoint | Izin | Isi |
|---|---|---|---|
| 8 | `GET /api/v1/fns/master/provinces` | `master.provinces` | Provinsi |
| 9 | `GET /api/v1/fns/master/cities` | `master.cities` | Kota/kabupaten |
| 10 | `GET /api/v1/fns/master/districts` | `master.districts` | Kecamatan |
| 11 | `GET /api/v1/fns/master/villages` | `master.villages` | Kelurahan/desa |

Semuanya data acuan: terbuka juga untuk kunci terbatas Depo, tanpa `created_at`/`updated_at`.

**`id` = ID wilayah Marketama**, sama dengan `province_id`/`city_id`/`district_id`/`village_id` di endpoint outlets,
areas, dan warehouses. Induk wilayah (provinsi, kota, kecamatan) dicocokkan dari nama wilayah di Enesis.

## Kolom

| Endpoint | Kolom |
|---|---|
| provinces (3) | `id`, `code`, `name` |
| cities (4) | `id`, `province_id`, `code`, `name` |
| districts (5) | `id`, `province_id`, `city_id`, `code`, `name` |
| villages (6) | `id`, `province_id`, `city_id`, `district_id`, `code`, `name` |

`code` = kode wilayah (kode BPS bila kode Marketama kosong); bisa null. `name` = nama wilayah.

## Contoh

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/cities" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"province_id","o":"=","v":11}]'
```

```json
"columns": ["id", "province_id", "code", "name"],
"rows": [[160, 11, "3172", "Kota Jakarta Timur"]]
```

Kelurahan berjumlah sekitar 80 ribu baris; ambil dengan `limit=8192` dan ikuti `next`, atau saring per
`city_id`/`district_id`.
