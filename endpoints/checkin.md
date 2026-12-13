# 12. List Check-ins (kunjungan outlet)

**GET** `/api/v1/fns/transactions/checkin`

Izin kunci: `transactions.checkin`. Kunci terbatas Depo hanya melihat kunjungan Depo tersebut.

Satu baris = satu check-in motoris di outlet. Data transaksi bertambah terus; untuk sinkron bertahap ambil baris baru
dengan `after` = `id` terbesar yang sudah Anda simpan, atau saring per `date_checkin`.

## Kolom (16)

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID kunjungan (dipakai di `sales.outlet_checkin_id`) |
| 2 | `salesperson_id` | angka | ID motoris ([employees](employees.md)) |
| 3 | `koordinator_id` | angka / null | Koordinator motoris **pada tanggal kunjungan** |
| 4 | `date_checkin` | tanggal | Tanggal kunjungan |
| 5 | `datetime_checkin` | waktu WIB | Waktu check-in |
| 6 | `datetime_checkout` | waktu WIB / null | Waktu check-out (null bila belum check-out) |
| 7 | `duration` | teks / null | Lama kunjungan dalam detik, mis. `"151"` |
| 8 | `outlet_id` | angka | ID outlet |
| 9 | `area_id` | angka / null | Area outlet |
| 10 | `warehouse_id` | angka / null | Depo |
| 11 | `recording_duration_seconds` | angka / null | Durasi rekaman suara (detik) |
| 12 | `recording_uploaded_at` | waktu WIB / null | Waktu rekaman diunggah |
| 13 | `category` | angka / null | Kategori tidak beli versi Marketama; hanya terisi untuk data lama dari Marketama |
| 14 | `description` | teks / null | Keterangan tidak beli. Data Enesis: keterangan, atau kode alasan bila tanpa keterangan (`toko_tutup`, `pemilik_tidak_ada`, `stok_masih_ada`, `tidak_ada_uang`, `harga`, `pilih_kompetitor`, `lainnya`) |
| 15 | `checkin_longitude` | desimal / null | Longitude saat check-in |
| 16 | `checkin_latitude` | desimal / null | Latitude saat check-in |

Sumber data: `trx_kunjungan`, `mk_outlet` (area), `motoris_koordinator`, `mobile_uploads`.

## Contoh

```bash
curl -G "https://<domain-enesis>/api/v1/fns/transactions/checkin" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"date_checkin","o":">=","v":"2026-12-01","l":"AND"},{"c":"date_checkin","o":"<=","v":"2026-12-31"}]'
```

```json
"columns": ["id", "salesperson_id", "koordinator_id", "date_checkin", "datetime_checkin", "datetime_checkout", "duration", "outlet_id", "area_id", "warehouse_id", "recording_duration_seconds", "recording_uploaded_at", "category", "description", "checkin_longitude", "checkin_latitude"],
"rows": [
  [1, 6, 5, "2026-12-02", "2026-12-02 09:24:12", "2026-12-02 09:26:45", "153", 1, 10, 1, 150, "2026-12-02 09:26:49", null, null, "106.9289694", "-6.1861327"],
  [2, 6, 5, "2026-12-02", "2026-12-02 09:40:00", "2026-12-02 09:41:10", "70", 3, 10, 1, 65, "2026-12-02 09:41:15", null, "toko_tutup", "106.9301000", "-6.1850000"]
]
```
