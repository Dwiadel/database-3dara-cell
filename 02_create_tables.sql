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
