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
