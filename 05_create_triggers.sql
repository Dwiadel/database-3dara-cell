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
