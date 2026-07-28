USE db_konter;

-- Data user (kasir/admin)
INSERT INTO user (nama, username, password, role) VALUES
('Andi', 'andi_kasir', 'hashed_password_1', 'kasir'),
('Sari', 'sari_kasir', 'hashed_password_2', 'kasir');

-- Data kategori produk
INSERT INTO kategori_produk (nama_kategori, tipe) VALUES
('Pulsa & Data', 'digital'),
('Aksesoris HP', 'fisik');

-- Data produk
INSERT INTO produk (id_kategori, nama_produk, jenis_produk, harga_beli, harga_jual) VALUES
(1, 'Pulsa Telkomsel 10rb', 'pulsa', 9500, 10000),
(2, 'Casing iPhone 13', 'casing', 35000, 45000),
(1, 'Paket Data 5GB XL', 'paket_data', 22000, 25000),
(2, 'Kabel Data Type-C', 'aksesoris', 15000, 20000);

-- Data stok awal
INSERT INTO stok (id_produk, jumlah_unit, saldo_digital, stok_minimum) VALUES
(1, 0, 200000.00, 100000),
(2, 3, 0.00, 10),
(3, 0, 200000.00, 100000),
(4, 5, 0.00, 10);

-- Data pelanggan
INSERT INTO pelanggan (nama, no_hp) VALUES
('Budi Santoso', '081234567890'),
('Rina Wati', '081298765432'),
('Dedi Kurniawan', '081355544433');

-- Contoh transaksi tunai
INSERT INTO transaksi (id_user, id_pelanggan, total_bayar, metode_bayar) VALUES
(1, 1, 45000, 'tunai');

INSERT INTO detail_transaksi (id_transaksi, id_produk, jumlah, harga_satuan, subtotal) VALUES
(1, 2, 1, 45000, 45000);

-- Contoh transaksi kasbon (otomatis memicu trigger trg_buat_kasbon)
INSERT INTO transaksi (id_user, id_pelanggan, total_bayar, metode_bayar) VALUES
(2, 2, 25000, 'kasbon');

INSERT INTO detail_transaksi (id_transaksi, id_produk, jumlah, harga_satuan, subtotal) VALUES
(2, 3, 1, 25000, 25000);
