# 13. List Sales, 14. List Sale Details

- [13. List Sales](#13-list-sales): `GET /api/v1/fns/transactions/sales`
- [14. List Sale Details](#14-list-sale-details): `GET /api/v1/fns/transactions/sale_details`

Kunci terbatas Depo hanya melihat penjualan Depo tersebut. **Penjualan yang dibatalkan tidak ikut** (beserta
detailnya). Data bertambah terus; untuk sinkron bertahap ambil baris baru dengan `after` = `id` terbesar yang sudah
Anda simpan, atau saring per `date_trans`.

## 13. List Sales

**GET** `/api/v1/fns/transactions/sales` · izin `transactions.sales`

Satu baris = satu nota penjualan.

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID penjualan (dipakai di `sale_details.sale_id`) |
| 2 | `outlet_checkin_id` | angka / null | ID kunjungan ([checkin](checkin.md)) |
| 3 | `canvas_id` | angka / null | ID muatan canvassing |
| 4 | `trans_code` | teks | Nomor nota |
| 5 | `outlet_id` | angka | ID outlet |
| 6 | `area_id` | angka / null | Area outlet |
| 7 | `salesperson_id` | angka | ID motoris |
| 8 | `date_trans` | tanggal | Tanggal transaksi |
| 9 | `datetime_trans` | waktu WIB | Waktu transaksi dicatat di HP |
| 10 | `effective_call_status` | `1` / `0` | `1` = effective call |
| 11 | `grand_total` | uang | Total nota |
| 12 | `total_discount` | uang | Total diskon |
| 13 | `total_item` | angka | Jumlah SKU |
| 14 | `total_qty` | desimal | Jumlah kuantitas, mis. `"6.5"` |
| 15 | `total_point` | angka | Total poin |
| 16 | `total_point_money` | uang / null | Poin × nilai rupiah per poin Depo (null bila Depo belum punya nilai poin) |
| 17 | `created_at` | waktu WIB | Waktu nota diterima server |

```bash
curl -G "https://<domain-enesis>/api/v1/fns/transactions/sales" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode "limit=1000" \
  --data-urlencode 'filter=[{"c":"date_trans","o":">=","v":"2026-12-01","l":"AND"},{"c":"date_trans","o":"<=","v":"2026-12-31"}]'
```

```json
"columns": ["id", "outlet_checkin_id", "canvas_id", "trans_code", "outlet_id", "area_id", "salesperson_id", "date_trans", "datetime_trans", "effective_call_status", "grand_total", "total_discount", "total_item", "total_qty", "total_point", "total_point_money", "created_at"],
"rows": [
  [1, 1, 7, "MB20261202-0000001", 1, 10, 6, "2026-12-02", "2026-12-02 09:51:13", 1, "101000.000", "0.000", 1, "6.5", 5, "1250.000", "2026-12-02 09:57:17"]
]
```

## 14. List Sale Details

**GET** `/api/v1/fns/transactions/sale_details` · izin `transactions.sale_details`

Satu baris = satu produk dalam nota.

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID detail |
| 2 | `sale_id` | angka | ID penjualan |
| 3 | `outlet_id` | angka | ID outlet |
| 4 | `area_id` | angka / null | Area outlet |
| 5 | `canvas_detail_id` | angka / null | ID item muatan canvassing untuk produk ini |
| 6 | `salesperson_id` | angka | ID motoris |
| 7 | `date_trans` | tanggal | Tanggal transaksi |
| 8 | `datetime_trans` | waktu WIB | Waktu transaksi |
| 9 | `effective_call_status` | `1` / `0` | Status effective call nota |
| 10 | `price` | uang | Harga satuan |
| 11 | `discount` | uang | Diskon per satuan |
| 12 | `total` | uang | Total baris |
| 13 | `total_discount` | uang | Diskon × kuantitas |
| 14 | `quantity` | desimal | Kuantitas |
| 15 | `product_id` | angka | ID produk ([sku](products.md#6-list-product-skus)) |
| 16 | `product_name` | teks | Nama produk |
| 17 | `purchase_detail_id` | null | Selalu null |
| 18 | `product_focus_status` | `1` / `0` | `1` = produk fokus pada tanggal transaksi |
| 19 | `point` | angka | Poin |
| 20 | `point_money` | uang / null | Poin × nilai rupiah per poin Depo |

```json
"columns": ["id", "sale_id", "outlet_id", "area_id", "canvas_detail_id", "salesperson_id", "date_trans", "datetime_trans", "effective_call_status", "price", "discount", "total", "total_discount", "quantity", "product_id", "product_name", "purchase_detail_id", "product_focus_status", "point", "point_money"],
"rows": [
  [1, 1, 1, 10, 21, 6, "2026-12-02", "2026-12-02 09:51:13", 1, "20000.000", "0.000", "20000.000", "0.000", "1", 2, "Soffell Bengkoang Hanger", null, 1, 1, "250.000"]
]
```

Sumber data: `trx_penjualan`, `trx_penjualan_item`, `mk_outlet` (area), `mk_produk`, `produk_fokus`,
`trx_canvassing_item`, `sales_point_conversion_per_warehouse`.
