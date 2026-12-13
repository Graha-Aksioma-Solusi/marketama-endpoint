# 4. Product Brands, 5. Product Categories, 6. Product SKUs

- [4. List Product Brands](#4-list-product-brands): `GET /api/v1/fns/master/products/brand`
- [5. List Product Categories](#5-list-product-categories): `GET /api/v1/fns/master/products/category`
- [6. List Product SKUs](#6-list-product-skus): `GET /api/v1/fns/master/products/sku`

Ketiganya data acuan: terbuka juga untuk kunci terbatas Depo.

## 4. List Product Brands

**GET** `/api/v1/fns/master/products/brand` · izin `master.products.brand`

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID merk (dipakai di `sku.brand_id`) |
| 2 | `code` | teks | Kode merk, mis. `BRD001` |
| 3 | `name` | teks | Nama merk |
| 4 | `created_at` | waktu WIB / null | Sama dengan `updated_at` (Enesis hanya mencatat waktu ubah) |
| 5 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir |

```bash
curl -G "https://<domain-enesis>/api/v1/fns/master/products/brand" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  --data-urlencode 'filter=[{"c":"name","o":"LIKE","v":"%sof%"}]'
```

```json
"columns": ["id", "code", "name", "created_at", "updated_at"],
"rows": [[1, "BRD001", "Soffell", "2026-03-01 11:59:14", "2026-03-01 11:59:14"]]
```

## 5. List Product Categories

**GET** `/api/v1/fns/master/products/category` · izin `master.products.category`

Kolom sama dengan [brand](#4-list-product-brands): `id`, `code`, `name`, `created_at`, `updated_at`. `id` dipakai di
`sku.category_id`.

```json
"rows": [[1, "CAT001", "Personal and Home Care", "2026-03-01 11:59:14", "2026-03-01 11:59:14"]]
```

## 6. List Product SKUs

**GET** `/api/v1/fns/master/products/sku` · izin `master.products.sku`

| # | Kolom | Tipe | Arti |
|---|---|---|---|
| 1 | `id` | angka | ID produk (dipakai di `sale_details.product_id`) |
| 2 | `code` | teks | Kode produk |
| 3 | `name` | teks | Nama produk |
| 4 | `packsize` | teks / null | Ukuran kemasan, mis. `10 GR` |
| 5 | `price` | uang / null | Harga jual |
| 6 | `spreading_price` | uang / null | Harga spreading |
| 7 | `max_retail_price` | uang / null | HET |
| 8 | `sale_discount` | null | Selalu null |
| 9 | `cost` | uang / null | Harga pokok (bila kosong: harga beli) |
| 10 | `info` | teks / null | Keterangan |
| 11 | `brand_id` | angka / null | ID merk |
| 12 | `unit_id` | angka / null | ID satuan |
| 13 | `category_id` | angka / null | ID kategori produk |
| 14 | `product_focus_status` | `1` / `0` | `1` = produk fokus yang berlaku hari ini |
| 15 | `drop_size` | desimal / null | Drop size |
| 16 | `created_at` | waktu WIB / null | Waktu produk pertama tercatat di Enesis |
| 17 | `updated_at` | waktu WIB / null | Waktu perubahan terakhir |

Sumber data: `mk_produk`, `produk_fokus`.

```json
"columns": ["id", "code", "name", "packsize", "price", "spreading_price", "max_retail_price", "sale_discount", "cost", "info", "brand_id", "unit_id", "category_id", "product_focus_status", "drop_size", "created_at", "updated_at"],
"rows": [
  [2, "1000631", "Soffell Bengkoang Hanger", "10 GR", "20000.000", "833.000", "833.000", null, "20000.000", "Anti nyamuk, Pcs/Karton: 24", 1, 1, 1, 1, "1", "2026-03-01 11:59:30", "2026-03-01 16:08:04"]
]
```

Produk fokus saja: `filter=[{"c":"product_focus_status","o":"=","v":1}]`.
