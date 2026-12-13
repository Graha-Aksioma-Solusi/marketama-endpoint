# 7. List Distributors

**GET** `/api/v1/fns/master/distributors`

Izin kunci: `master.distributors`. Kunci terbatas Depo hanya melihat distributor yang `warehouse_id`-nya termasuk Depo
tersebut.

## Kolom (17)

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID distributor |
| 2 | `code` | teks | Kode distributor |
| 3 | `name` | teks | Nama distributor |
| 4 | `warehouse_id` | angka / null | Depo yang dilayani. Bila lebih dari satu: Depo dengan ID terkecil |
| 5 | `phone` | teks / null | Telepon |
| 6 | `contact_person1` | teks / null | Kontak |
| 7 | `contact_person2` | null | Selalu null (Enesis menyimpan satu kontak) |
| 8 | `address` | teks / null | Alamat |
| 9 | `last_transaction` | null | Selalu null |
| 10–12 | `trans_this_month`, `trans_this_year`, `trans_total` | null | Selalu null |
| 13–15 | `freq_trans_this_month`, `freq_trans_this_year`, `freq_trans_total` | null | Selalu null |
| 16 | `created_at` | waktu WIB / null | Waktu dibuat |
| 17 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir |

Ringkasan transaksi pembelian distributor (kolom 9–15) tidak ada di Enesis.

Sumber data: `mk_distributor`, `mk_distributor_depo`.

## Contoh

```json
"columns": ["id", "code", "name", "warehouse_id", "phone", "contact_person1", "contact_person2", "address", "last_transaction", "trans_this_month", "trans_this_year", "trans_total", "freq_trans_this_month", "freq_trans_this_year", "freq_trans_total", "created_at", "updated_at"],
"rows": [
  [1, "DIST001", "PT Distributor Contoh", 1, "021-0000000", "Nama Kontak", null, "Jl. Contoh No. 1", null, null, null, null, null, null, null, "2026-03-01 11:59:29", "2026-03-01 11:59:29"]
]
```
