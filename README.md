# Database 3 Dara Cell (db_konter)

Perancangan dan Implementasi Basis Data untuk Manajemen Transaksi, Stok, dan Modal pada Usaha Konter Pulsa dan Aksesoris Handphone (3 Dara Cell), disusun untuk memenuhi tugas Mata Kuliah Manajemen Administrasi Basis Data.

## Struktur Folder

```
sql/
  00_full_script.sql        -> gabungan seluruh script (paling mudah dipakai, tinggal SOURCE sekali)
  01_create_database.sql    -> pembuatan database db_konter
  02_create_tables.sql      -> seluruh CREATE TABLE (10 tabel)
  03_create_views.sql       -> view laporan penjualan & stok menipis
  04_create_procedures.sql  -> stored procedure transaksi & pelunasan kasbon
  05_create_triggers.sql    -> trigger pengurangan stok & pembuatan kasbon otomatis
  06_insert_data.sql        -> contoh data uji (user, produk, pelanggan, transaksi)

screenshots/
  lampiran_E_script_sql/    -> screenshot hasil eksekusi script SQL
  lampiran_F_pengujian/     -> screenshot pengujian trigger, view, stored procedure
```

## Cara Menjalankan

1. Buka phpMyAdmin atau MySQL Workbench / HeidiSQL
2. Import atau jalankan `sql/00_full_script.sql` (paling praktis, sudah mencakup semua tahap)
3. Atau jalankan satu per satu sesuai urutan nomor file (01 sampai 06) jika ingin melihat setiap tahap secara terpisah

## Entitas Basis Data

user, kategori_produk, produk, stok, riwayat_stok, modal, pelanggan, transaksi, detail_transaksi, kasbon

## Penyusun

Adel — Program Studi Sistem Informasi, Universitas Malikussaleh
