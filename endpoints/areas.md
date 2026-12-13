# 2. List Areas

**GET** `/api/v1/fns/master/areas`

Izin kunci: `master.areas`. Kunci terbatas Depo hanya melihat area Depo tersebut.

## Kolom (13)

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID area (dipakai di `area_id` endpoint lain) |
| 2 | `code` | teks | Kode area |
| 3 | `name` | teks | Nama area |
| 4 | `province_id` | angka / null | ID provinsi ([wilayah](wilayah.md)), dari kelurahan area |
| 5 | `city_id` | angka / null | ID kota/kabupaten |
| 6 | `district_id` | angka / null | ID kecamatan |
| 7 | `village_id` | angka / null | ID kelurahan/desa |
| 8 | `warehouse_id` | angka / null | Depo pemilik area |
| 9 | `polygon` | teks / null | Batas area apa adanya dari Enesis (GeoJSON, mis. `{"type":"MultiPolygon",...}`) |
| 10 | `price_used` | null | Selalu null |
| 11 | `info` | null | Selalu null |
| 12 | `created_at` | waktu WIB / null | Sama dengan `updated_at` (Enesis hanya mencatat waktu ubah area) |
| 13 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir area/poligon |

Sumber data: `mk_area`, `kelurahan`.

## Contoh

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/areas" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1" \
  --data-urlencode 'filter=[{"c":"warehouse_id","o":"=","v":1}]'
```

```json
"columns": ["id", "code", "name", "province_id", "city_id", "district_id", "village_id", "warehouse_id", "polygon", "price_used", "info", "created_at", "updated_at"],
"rows": [
  [10, "AREA-20260308-0001", "Cakung Barat", 11, 160, 2001, 30001, 1, "{\"type\":\"MultiPolygon\",\"coordinates\":[...]}", null, null, "2026-03-08 18:41:11", "2026-03-08 18:41:11"]
]
```

Poligon bisa panjang; untuk daftar area saja, abaikan kolom `polygon` di sisi Anda.
