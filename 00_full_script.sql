-- =============================================================
-- Database: db_konter
-- Deskripsi: Basis data untuk manajemen transaksi, stok, dan modal
--            pada usaha konter pulsa, paket data, top up e-wallet,
--            dan aksesoris handphone (3 Dara Cell)
-- =============================================================

CREATE DATABASE IF NOT EXISTS db_konter
CHARACTER SET utf8mb4
COLLATE utf8mb4_general_ci;

USE db_konter;
USE db_konter;

CREATE TABLE user (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin','kasir','owner') NOT NULL
);

CREATE TABLE kategori_produk (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(50) NOT NULL,
    tipe ENUM('digital','fisik') NOT NULL
);

CREATE TABLE produk (
    id_produk INT AUTO_INCREMENT PRIMARY KEY,
    id_kategori INT NOT NULL,
    nama_produk VARCHAR(100) NOT NULL,
    jenis_produk VARCHAR(50) NOT NULL,
    harga_beli DECIMAL(12,2) NOT NULL,
    harga_jual DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (id_kategori) REFERENCES kategori_produk(id_kategori)
);

CREATE TABLE stok (
    id_stok INT AUTO_INCREMENT PRIMARY KEY,
    id_produk INT NOT NULL UNIQUE,
    jumlah_unit INT DEFAULT 0,
    saldo_digital DECIMAL(12,2) DEFAULT 0,
    stok_minimum INT DEFAULT 0,
    FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
);

CREATE TABLE riwayat_stok (
    id_riwayat INT AUTO_INCREMENT PRIMARY KEY,
    id_produk INT NOT NULL,
    id_user INT NOT NULL,
    tipe_perubahan ENUM('masuk','keluar') NOT NULL,
    jumlah DECIMAL(12,2) NOT NULL,
    tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
    FOREIGN KEY (id_user) REFERENCES user(id_user)
);

CREATE TABLE modal (
    id_modal INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NOT NULL,
    jenis ENUM('masuk','keluar') NOT NULL,
    nominal DECIMAL(12,2) NOT NULL,
    tanggal DATE NOT NULL,
    keterangan VARCHAR(255),
    FOREIGN KEY (id_user) REFERENCES user(id_user)
);

CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    no_hp VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE transaksi (
    id_transaksi INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NOT NULL,
    id_pelanggan INT NULL,
    tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_bayar DECIMAL(12,2) NOT NULL,
    metode_bayar ENUM('tunai','kasbon') NOT NULL,
    FOREIGN KEY (id_user) REFERENCES user(id_user),
    FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
);

CREATE TABLE detail_transaksi (
    id_detail INT AUTO_INCREMENT PRIMARY KEY,
    id_transaksi INT NOT NULL,
    id_produk INT NOT NULL,
    jumlah INT NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(14,2) NOT NULL,
    FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi),
    FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
);

CREATE TABLE kasbon (
    id_kasbon INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan INT NOT NULL,
    id_transaksi INT NOT NULL,
    jumlah DECIMAL(12,2) NOT NULL,
    status_lunas ENUM('belum','lunas') DEFAULT 'belum',
    jatuh_tempo DATE,
    FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan),
    FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi)
);
USE db_konter;

-- View 1: Laporan penjualan harian
CREATE VIEW view_penjualan_harian AS
SELECT
    DATE(t.tanggal) AS tanggal_transaksi,
    COUNT(DISTINCT t.id_transaksi) AS jumlah_transaksi,
    SUM(t.total_bayar) AS total_penjualan
FROM transaksi t
GROUP BY DATE(t.tanggal);

-- View 2: Produk dengan stok menipis (di bawah ambang minimum)
CREATE VIEW view_stok_menipis AS
SELECT
    p.id_produk,
    p.nama_produk,
    s.jumlah_unit,
    s.saldo_digital,
    s.stok_minimum
FROM produk p
JOIN stok s ON p.id_produk = s.id_produk
WHERE s.jumlah_unit < s.stok_minimum
   OR s.saldo_digital < s.stok_minimum;
USE db_konter;

DELIMITER $$

CREATE PROCEDURE sp_tambah_transaksi (
    IN p_id_user INT,
    IN p_id_pelanggan INT,
    IN p_metode_bayar VARCHAR(20),
    IN p_id_produk INT,
    IN p_jumlah INT,
    IN p_harga_satuan DECIMAL(12,2)
)
BEGIN
    DECLARE v_id_transaksi INT;
    DECLARE v_subtotal DECIMAL(12,2);

    SET v_subtotal = p_jumlah * p_harga_satuan;

    INSERT INTO transaksi (id_user, id_pelanggan, total_bayar, metode_bayar)
    VALUES (p_id_user, p_id_pelanggan, v_subtotal, p_metode_bayar);

    SET v_id_transaksi = LAST_INSERT_ID();

    INSERT INTO detail_transaksi (id_transaksi, id_produk, jumlah, harga_satuan, subtotal)
    VALUES (v_id_transaksi, p_id_produk, p_jumlah, p_harga_satuan, v_subtotal);
END$$

CREATE PROCEDURE sp_lunasi_kasbon (
    IN p_id_kasbon INT
)
BEGIN
    UPDATE kasbon
    SET status_lunas = 'lunas'
    WHERE id_kasbon = p_id_kasbon;
END$$

DELIMITER ;
USE db_konter;

DELIMITER $$

-- Trigger 1: Mengurangi stok otomatis sesuai kategori produk
-- dan mencatat riwayat mutasi setelah item transaksi ditambahkan
DROP TRIGGER IF EXISTS trg_kurangi_stok$$
CREATE TRIGGER trg_kurangi_stok
AFTER INSERT ON detail_transaksi
FOR EACH ROW
BEGIN
    DECLARE v_tipe VARCHAR(20);

    SELECT kp.tipe INTO v_tipe
    FROM produk p
    JOIN kategori_produk kp ON p.id_kategori = kp.id_kategori
    WHERE p.id_produk = NEW.id_produk;

    IF v_tipe = 'fisik' THEN
        UPDATE stok SET jumlah_unit = jumlah_unit - NEW.jumlah
        WHERE id_produk = NEW.id_produk;
    ELSE
        UPDATE stok SET saldo_digital = saldo_digital - NEW.subtotal
        WHERE id_produk = NEW.id_produk;
    END IF;

    INSERT INTO riwayat_stok (id_produk, id_user, tipe_perubahan, jumlah, tanggal)
    SELECT NEW.id_produk, t.id_user, 'keluar', NEW.jumlah, NOW()
    FROM transaksi t
    WHERE t.id_transaksi = NEW.id_transaksi;
END$$

-- Trigger 2: Membuat entri kasbon otomatis saat metode bayar = kasbon
DROP TRIGGER IF EXISTS trg_buat_kasbon$$
CREATE TRIGGER trg_buat_kasbon
AFTER INSERT ON transaksi
FOR EACH ROW
BEGIN
    IF NEW.metode_bayar = 'kasbon' THEN
        INSERT INTO kasbon (id_pelanggan, id_transaksi, jumlah, status_lunas)
        VALUES (NEW.id_pelanggan, NEW.id_transaksi, NEW.total_bayar, 'belum');
    END IF;
END$$

DELIMITER ;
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
