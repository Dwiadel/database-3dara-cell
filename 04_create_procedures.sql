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
