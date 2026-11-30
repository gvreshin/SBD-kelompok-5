-- =====================================================================
-- 04_testing.sql
-- Proyek : Sistem Kasir & Inventaris Kedai Kopi (Kedai Nusantara)
-- DBMS   : Oracle Database 12c atau lebih baru
-- Prasyarat: Jalankan 01_create_tables.sql dan 02_insert_data.sql.
-- Jalankan sebagai Script (F5) di SQL Developer agar blok PL/SQL dan
-- DBMS_OUTPUT berjalan. Aktifkan panel DBMS Output untuk melihat hasil.
-- Seluruh DML uji memakai SAVEPOINT/ROLLBACK dan tidak menyimpan perubahan.
-- =====================================================================

SET SERVEROUTPUT ON

-- ---------------------------------------------------------------------
-- 1. Pemeriksaan keberadaan tujuh tabel.
-- Harapan: 7 baris; jika kurang, struktur belum lengkap.
-- ---------------------------------------------------------------------
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
    'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
)
ORDER BY table_name;

SELECT COUNT(*) AS JUMLAH_TABEL_DITEMUKAN
FROM user_tables
WHERE table_name IN (
    'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
    'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
);

-- ---------------------------------------------------------------------
-- 2. Pemeriksaan struktur kolom aktual:
--    tipe, panjang, presisi, skala, dan nullable.
-- Bandingkan dengan rancangan pada SBD/rancangan database.md.
-- USER_TAB_COLUMNS.CHAR_LENGTH menunjukkan panjang karakter VARCHAR2.
-- ---------------------------------------------------------------------
SELECT table_name, column_id, column_name, data_type,
       data_length, char_length, char_used,
       data_precision, data_scale, nullable, data_default
FROM user_tab_columns
WHERE table_name IN (
    'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
    'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
)
ORDER BY table_name, column_id;

-- Pemeriksaan jenis, status, dan kolom constraint.
-- Harapan: setiap tabel memiliki PK; constraint aktif (STATUS=ENABLED).
SELECT c.table_name, c.constraint_name, c.constraint_type,
       c.status, cc.column_name, cc.position,
       c.r_constraint_name
FROM user_constraints c
LEFT JOIN user_cons_columns cc
       ON cc.constraint_name = c.constraint_name
      AND cc.table_name = c.table_name
WHERE c.table_name IN (
    'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
    'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
)
ORDER BY c.table_name, c.constraint_name, cc.position;

-- Pemeriksaan relasi FK beserta tabel/kolom induknya.
SELECT fk.table_name AS TABEL_ANAK,
       fkc.column_name AS KOLOM_FK,
       pk.table_name AS TABEL_INDUK,
       pkc.column_name AS KOLOM_REFERENSI,
       fk.constraint_name, fk.status
FROM user_constraints fk
JOIN user_cons_columns fkc
  ON fkc.constraint_name = fk.constraint_name
 AND fkc.table_name = fk.table_name
JOIN user_constraints pk
  ON pk.constraint_name = fk.r_constraint_name
JOIN user_cons_columns pkc
  ON pkc.constraint_name = pk.constraint_name
 AND pkc.table_name = pk.table_name
 AND pkc.position = fkc.position
WHERE fk.constraint_type = 'R'
  AND fk.table_name IN (
      'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
      'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
  )
ORDER BY fk.table_name, fk.constraint_name, fkc.position;

-- Pemeriksaan PK serta metadata NOT NULL. Semua kolom PK wajib NOT NULL.
SELECT c.table_name, cc.column_name, col.nullable,
       c.constraint_name, c.status
FROM user_constraints c
JOIN user_cons_columns cc
  ON cc.constraint_name = c.constraint_name
 AND cc.table_name = c.table_name
JOIN user_tab_columns col
  ON col.table_name = cc.table_name
 AND col.column_name = cc.column_name
WHERE c.constraint_type = 'P'
  AND c.table_name IN (
      'PELANGGAN', 'KARYAWAN', 'MENU', 'TRANSAKSI',
      'DETAIL_TRANSAKSI', 'BAHAN_BAKU', 'KOMPOSISI_MENU'
  )
ORDER BY c.table_name, cc.position;

-- Pemeriksaan index yang dibuat oleh 01_create_tables.sql.
SELECT index_name, table_name, uniqueness, status
FROM user_indexes
WHERE index_name IN (
    'IDX_TRANSAKSI_PELANGGAN', 'IDX_TRANSAKSI_KARYAWAN',
    'IDX_DETAIL_TRANSAKSI', 'IDX_DETAIL_MENU',
    'IDX_KOMPOSISI_MENU', 'IDX_KOMPOSISI_BAHAN'
)
ORDER BY index_name;

-- ---------------------------------------------------------------------
-- 3. Uji duplikasi Primary Key.
-- Data uji 02_insert_data.sql menggunakan ID=1 pada setiap tabel.
-- Harapan setiap blok: LULUS (ORA-00001); jika insert diterima, GAGAL.
-- ---------------------------------------------------------------------
BEGIN
    SAVEPOINT uji_pk_pelanggan;
    INSERT INTO PELANGGAN
        (ID_PELANGGAN, NAMA_PELANGGAN, NO_TELEPON, POIN_LOYALITAS, TANGGAL_DAFTAR)
    VALUES (1, 'Uji PK', '089900000001', 0, SYSDATE);
    ROLLBACK TO uji_pk_pelanggan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK PELANGGAN diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_pelanggan;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK PELANGGAN menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_pelanggan;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK PELANGGAN: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_karyawan;
    INSERT INTO KARYAWAN (ID_KARYAWAN, NAMA_KARYAWAN, JABATAN, NO_TELEPON)
    VALUES (1, 'Uji PK', 'Kasir', '089900000002');
    ROLLBACK TO uji_pk_karyawan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK KARYAWAN diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_karyawan;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK KARYAWAN menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_karyawan;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK KARYAWAN: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_menu;
    INSERT INTO MENU (ID_MENU, NAMA_MENU, KATEGORI, HARGA_SATUAN)
    VALUES (1, 'Uji PK', 'KOPI', 1000);
    ROLLBACK TO uji_pk_menu;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK MENU diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_menu;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK MENU menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_menu;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK MENU: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_bahan;
    INSERT INTO BAHAN_BAKU
        (ID_BAHAN, NAMA_BAHAN, SATUAN_UKUR, STOK_TERSEDIA, BATAS_MINIMUM)
    VALUES (1, 'Uji PK', 'GRAM', 1, 0);
    ROLLBACK TO uji_pk_bahan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK BAHAN_BAKU diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_bahan;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK BAHAN_BAKU menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_bahan;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK BAHAN_BAKU: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_transaksi;
    INSERT INTO TRANSAKSI
        (ID_TRANSAKSI, ID_PELANGGAN, ID_KARYAWAN, WAKTU_TRANSAKSI,
         METODE_BAYAR, TOTAL_BAYAR)
    VALUES (1, NULL, 1, SYSTIMESTAMP, 'TUNAI', 0);
    ROLLBACK TO uji_pk_transaksi;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK TRANSAKSI diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_transaksi;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK TRANSAKSI menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_transaksi;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK TRANSAKSI: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_detail;
    INSERT INTO DETAIL_TRANSAKSI
        (ID_DETAIL, ID_TRANSAKSI, ID_MENU, JUMLAH_BELI,
         HARGA_SAAT_TRANSAKSI, SUBTOTAL)
    VALUES (1, 1, 1, 1, 22000, 22000);
    ROLLBACK TO uji_pk_detail;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK DETAIL_TRANSAKSI diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_detail;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK DETAIL_TRANSAKSI menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_detail;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK DETAIL_TRANSAKSI: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_pk_komposisi;
    INSERT INTO KOMPOSISI_MENU (ID_KOMPOSISI, ID_MENU, ID_BAHAN, TAKARAN_PAKAI)
    VALUES (1, 1, 1, 1);
    ROLLBACK TO uji_pk_komposisi;
    DBMS_OUTPUT.PUT_LINE('GAGAL: duplikasi PK KOMPOSISI_MENU diterima.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_pk_komposisi;
        DBMS_OUTPUT.PUT_LINE('LULUS: PK KOMPOSISI_MENU menolak ID duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_pk_komposisi;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji PK KOMPOSISI_MENU: ' || SQLERRM);
END;
/

-- PK metadata diperiksa di atas. Karena semua kolom ID memakai
-- GENERATED BY DEFAULT ON NULL AS IDENTITY, INSERT ID=NULL menghasilkan ID
-- baru; input NULL tidak dapat dipakai untuk menguji penolakan PK NOT NULL.

-- ---------------------------------------------------------------------
-- 4. Uji Foreign Key terhadap nilai induk yang tidak ada.
-- Nilai uji diambil dari MAX(ID)+1 sehingga tidak memakai data induk.
-- Harapan setiap blok: LULUS (ORA-02291).
-- ---------------------------------------------------------------------
DECLARE
    v_missing_id PELANGGAN.ID_PELANGGAN%TYPE;
BEGIN
    SELECT NVL(MAX(ID_PELANGGAN), 0) + 1 INTO v_missing_id FROM PELANGGAN;
    SAVEPOINT uji_fk_transaksi_pelanggan;
    INSERT INTO TRANSAKSI
        (ID_PELANGGAN, ID_KARYAWAN, WAKTU_TRANSAKSI, METODE_BAYAR, TOTAL_BAYAR)
    VALUES (v_missing_id, 1, SYSTIMESTAMP, 'TUNAI', 0);
    ROLLBACK TO uji_fk_transaksi_pelanggan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK TRANSAKSI.PELANGGAN menerima ID yang tidak ada.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_transaksi_pelanggan;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK TRANSAKSI.PELANGGAN menolak ID yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK TRANSAKSI.PELANGGAN: ' || SQLERRM);
        END IF;
END;
/

DECLARE
    v_missing_id KARYAWAN.ID_KARYAWAN%TYPE;
BEGIN
    SELECT NVL(MAX(ID_KARYAWAN), 0) + 1 INTO v_missing_id FROM KARYAWAN;
    SAVEPOINT uji_fk_transaksi_karyawan;
    INSERT INTO TRANSAKSI
        (ID_KARYAWAN, WAKTU_TRANSAKSI, METODE_BAYAR, TOTAL_BAYAR)
    VALUES (v_missing_id, SYSTIMESTAMP, 'TUNAI', 0);
    ROLLBACK TO uji_fk_transaksi_karyawan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK TRANSAKSI.KARYAWAN menerima ID yang tidak ada.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_transaksi_karyawan;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK TRANSAKSI.KARYAWAN menolak ID yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK TRANSAKSI.KARYAWAN: ' || SQLERRM);
        END IF;
END;
/

DECLARE
    v_missing_id TRANSAKSI.ID_TRANSAKSI%TYPE;
BEGIN
    SELECT NVL(MAX(ID_TRANSAKSI), 0) + 1 INTO v_missing_id FROM TRANSAKSI;
    SAVEPOINT uji_fk_detail_transaksi;
    INSERT INTO DETAIL_TRANSAKSI
        (ID_TRANSAKSI, ID_MENU, JUMLAH_BELI, HARGA_SAAT_TRANSAKSI, SUBTOTAL)
    VALUES (v_missing_id, 1, 1, 22000, 22000);
    ROLLBACK TO uji_fk_detail_transaksi;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK DETAIL_TRANSAKSI menerima ID transaksi yatim.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_detail_transaksi;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK DETAIL_TRANSAKSI menolak ID transaksi yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK DETAIL_TRANSAKSI: ' || SQLERRM);
        END IF;
END;
/

DECLARE
    v_missing_id MENU.ID_MENU%TYPE;
BEGIN
    SELECT NVL(MAX(ID_MENU), 0) + 1 INTO v_missing_id FROM MENU;
    SAVEPOINT uji_fk_detail_menu;
    INSERT INTO DETAIL_TRANSAKSI
        (ID_TRANSAKSI, ID_MENU, JUMLAH_BELI, HARGA_SAAT_TRANSAKSI, SUBTOTAL)
    VALUES (1, v_missing_id, 1, 22000, 22000);
    ROLLBACK TO uji_fk_detail_menu;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK DETAIL_TRANSAKSI menerima ID menu yatim.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_detail_menu;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK DETAIL_TRANSAKSI menolak ID menu yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK DETAIL_TRANSAKSI-MENU: ' || SQLERRM);
        END IF;
END;
/

DECLARE
    v_missing_id MENU.ID_MENU%TYPE;
BEGIN
    SELECT NVL(MAX(ID_MENU), 0) + 1 INTO v_missing_id FROM MENU;
    SAVEPOINT uji_fk_komposisi_menu;
    INSERT INTO KOMPOSISI_MENU (ID_MENU, ID_BAHAN, TAKARAN_PAKAI)
    VALUES (v_missing_id, 1, 1);
    ROLLBACK TO uji_fk_komposisi_menu;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK KOMPOSISI_MENU menerima ID menu yatim.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_komposisi_menu;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK KOMPOSISI_MENU menolak ID menu yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK KOMPOSISI_MENU-MENU: ' || SQLERRM);
        END IF;
END;
/

DECLARE
    v_missing_id BAHAN_BAKU.ID_BAHAN%TYPE;
BEGIN
    SELECT NVL(MAX(ID_BAHAN), 0) + 1 INTO v_missing_id FROM BAHAN_BAKU;
    SAVEPOINT uji_fk_komposisi_bahan;
    INSERT INTO KOMPOSISI_MENU (ID_MENU, ID_BAHAN, TAKARAN_PAKAI)
    VALUES (1, v_missing_id, 1);
    ROLLBACK TO uji_fk_komposisi_bahan;
    DBMS_OUTPUT.PUT_LINE('GAGAL: FK KOMPOSISI_MENU menerima ID bahan yatim.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_fk_komposisi_bahan;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: FK KOMPOSISI_MENU menolak ID bahan yatim.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji FK KOMPOSISI_MENU-BAHAN: ' || SQLERRM);
        END IF;
END;
/

-- ---------------------------------------------------------------------
-- 5. Uji UNIQUE, NOT NULL, CHECK, dan DEFAULT.
-- Tiap insert yang lolos atau gagal di-rollback ke savepoint.
-- ---------------------------------------------------------------------
BEGIN
    SAVEPOINT uji_unique_telepon;
    INSERT INTO PELANGGAN
        (NAMA_PELANGGAN, NO_TELEPON, POIN_LOYALITAS, TANGGAL_DAFTAR)
    VALUES ('Uji UNIQUE', '081234567801', 0, SYSDATE);
    ROLLBACK TO uji_unique_telepon;
    DBMS_OUTPUT.PUT_LINE('GAGAL: UNIQUE NO_TELEPON menerima nomor duplikat.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO uji_unique_telepon;
        DBMS_OUTPUT.PUT_LINE('LULUS: UNIQUE NO_TELEPON menolak nomor duplikat.');
    WHEN OTHERS THEN
        ROLLBACK TO uji_unique_telepon;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji UNIQUE: ' || SQLERRM);
END;
/

BEGIN
    SAVEPOINT uji_not_null;
    INSERT INTO PELANGGAN
        (NAMA_PELANGGAN, NO_TELEPON, POIN_LOYALITAS, TANGGAL_DAFTAR)
    VALUES (NULL, '089900000003', 0, SYSDATE);
    ROLLBACK TO uji_not_null;
    DBMS_OUTPUT.PUT_LINE('GAGAL: NOT NULL NAMA_PELANGGAN menerima NULL.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_not_null;
        IF SQLCODE = -1400 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: NOT NULL NAMA_PELANGGAN menolak NULL.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji NOT NULL: ' || SQLERRM);
        END IF;
END;
/

BEGIN
    SAVEPOINT uji_check_poin;
    INSERT INTO PELANGGAN
        (NAMA_PELANGGAN, NO_TELEPON, POIN_LOYALITAS, TANGGAL_DAFTAR)
    VALUES ('Uji CHECK', '089900000004', -1, SYSDATE);
    ROLLBACK TO uji_check_poin;
    DBMS_OUTPUT.PUT_LINE('GAGAL: CHECK POIN_LOYALITAS menerima nilai negatif.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_check_poin;
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: CHECK POIN_LOYALITAS menolak nilai negatif.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji CHECK poin: ' || SQLERRM);
        END IF;
END;
/

BEGIN
    SAVEPOINT uji_check_status;
    INSERT INTO KARYAWAN (NAMA_KARYAWAN, JABATAN, NO_TELEPON, STATUS_AKTIF)
    VALUES ('Uji CHECK', 'Kasir', '089900000005', 'CUTI');
    ROLLBACK TO uji_check_status;
    DBMS_OUTPUT.PUT_LINE('GAGAL: CHECK STATUS_AKTIF menerima nilai CUTI.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_check_status;
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: CHECK STATUS_AKTIF menolak nilai CUTI.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji CHECK status: ' || SQLERRM);
        END IF;
END;
/

BEGIN
    SAVEPOINT uji_check_jumlah;
    INSERT INTO DETAIL_TRANSAKSI
        (ID_TRANSAKSI, ID_MENU, JUMLAH_BELI, HARGA_SAAT_TRANSAKSI, SUBTOTAL)
    VALUES (1, 1, 0, 22000, 0);
    ROLLBACK TO uji_check_jumlah;
    DBMS_OUTPUT.PUT_LINE('GAGAL: CHECK JUMLAH_BELI menerima nol.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_check_jumlah;
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: CHECK JUMLAH_BELI menolak nol.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji CHECK jumlah: ' || SQLERRM);
        END IF;
END;
/

BEGIN
    SAVEPOINT uji_check_subtotal;
    INSERT INTO DETAIL_TRANSAKSI
        (ID_TRANSAKSI, ID_MENU, JUMLAH_BELI, HARGA_SAAT_TRANSAKSI, SUBTOTAL)
    VALUES (1, 1, 1, 22000, 1);
    ROLLBACK TO uji_check_subtotal;
    DBMS_OUTPUT.PUT_LINE('GAGAL: CHECK SUBTOTAL menerima hasil yang salah.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_check_subtotal;
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('LULUS: CHECK SUBTOTAL menolak hasil yang salah.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('GAGAL: uji CHECK subtotal: ' || SQLERRM);
        END IF;
END;
/

-- Menguji CHECK lain yang diterapkan implementasi. Setiap INSERT sengaja
-- invalid hanya pada aturan CHECK yang dituju; procedure melakukan rollback.
DECLARE
    PROCEDURE test_check(p_label VARCHAR2, p_sql VARCHAR2) IS
        v_error NUMBER;
    BEGIN
        SAVEPOINT uji_satu_check;
        EXECUTE IMMEDIATE p_sql;
        ROLLBACK TO uji_satu_check;
        DBMS_OUTPUT.PUT_LINE('GAGAL: CHECK ' || p_label || ' menerima data invalid.');
    EXCEPTION
        WHEN OTHERS THEN
            v_error := SQLCODE;
            ROLLBACK TO uji_satu_check;
            IF v_error = -2290 THEN
                DBMS_OUTPUT.PUT_LINE('LULUS: CHECK ' || p_label || ' menolak data invalid.');
            ELSE
                DBMS_OUTPUT.PUT_LINE('GAGAL: uji CHECK ' || p_label || ': ' || SQLERRM);
            END IF;
    END;
BEGIN
    test_check('MENU.KATEGORI',
        'INSERT INTO MENU (NAMA_MENU, KATEGORI, HARGA_SATUAN) ' ||
        'VALUES (''Uji CHECK'', ''LAIN'', 1000)');
    test_check('MENU.HARGA_SATUAN',
        'INSERT INTO MENU (NAMA_MENU, KATEGORI, HARGA_SATUAN) ' ||
        'VALUES (''Uji CHECK'', ''KOPI'', -1)');
    test_check('MENU.STATUS_TERSEDIA',
        'INSERT INTO MENU (NAMA_MENU, KATEGORI, HARGA_SATUAN, STATUS_TERSEDIA) ' ||
        'VALUES (''Uji CHECK'', ''KOPI'', 1000, ''DIJUAL'')');
    test_check('BAHAN_BAKU.SATUAN_UKUR',
        'INSERT INTO BAHAN_BAKU (NAMA_BAHAN, SATUAN_UKUR, STOK_TERSEDIA, BATAS_MINIMUM) ' ||
        'VALUES (''Uji CHECK'', ''KILOGRAM'', 1, 0)');
    test_check('BAHAN_BAKU.STOK_TERSEDIA',
        'INSERT INTO BAHAN_BAKU (NAMA_BAHAN, SATUAN_UKUR, STOK_TERSEDIA, BATAS_MINIMUM) ' ||
        'VALUES (''Uji CHECK'', ''GRAM'', -1, 0)');
    test_check('BAHAN_BAKU.BATAS_MINIMUM',
        'INSERT INTO BAHAN_BAKU (NAMA_BAHAN, SATUAN_UKUR, STOK_TERSEDIA, BATAS_MINIMUM) ' ||
        'VALUES (''Uji CHECK'', ''GRAM'', 1, -1)');
    test_check('TRANSAKSI.METODE_BAYAR',
        'INSERT INTO TRANSAKSI (ID_KARYAWAN, WAKTU_TRANSAKSI, METODE_BAYAR, TOTAL_BAYAR) ' ||
        'VALUES (1, SYSTIMESTAMP, ''TRANSFER'', 0)');
    test_check('TRANSAKSI.TOTAL_BAYAR',
        'INSERT INTO TRANSAKSI (ID_KARYAWAN, WAKTU_TRANSAKSI, METODE_BAYAR, TOTAL_BAYAR) ' ||
        'VALUES (1, SYSTIMESTAMP, ''TUNAI'', -1)');
    test_check('DETAIL_TRANSAKSI.HARGA_SAAT_TRANSAKSI',
        'INSERT INTO DETAIL_TRANSAKSI ' ||
        '(ID_TRANSAKSI, ID_MENU, JUMLAH_BELI, HARGA_SAAT_TRANSAKSI, SUBTOTAL) ' ||
        'VALUES (1, 1, 1, -1, -1)');
    test_check('KOMPOSISI_MENU.TAKARAN_PAKAI',
        'INSERT INTO KOMPOSISI_MENU (ID_MENU, ID_BAHAN, TAKARAN_PAKAI) ' ||
        'VALUES (1, 1, 0)');
END;
/

-- Uji DEFAULT dengan memasukkan karyawan uji tanpa ID dan STATUS_AKTIF.
-- ID otomatis, poin/tanggal daftar, status karyawan/menu, dan waktu transaksi
-- harus terisi; seluruh perubahan dibatalkan setelah nilai diperiksa.
DECLARE
    v_pelanggan PELANGGAN.ID_PELANGGAN%TYPE;
    v_karyawan KARYAWAN.ID_KARYAWAN%TYPE;
    v_menu MENU.ID_MENU%TYPE;
    v_poin PELANGGAN.POIN_LOYALITAS%TYPE;
    v_tanggal PELANGGAN.TANGGAL_DAFTAR%TYPE;
    v_status_karyawan KARYAWAN.STATUS_AKTIF%TYPE;
    v_status_menu MENU.STATUS_TERSEDIA%TYPE;
    v_waktu TRANSAKSI.WAKTU_TRANSAKSI%TYPE;
    v_mulai TIMESTAMP;
BEGIN
    SAVEPOINT uji_default;
    v_mulai := SYSTIMESTAMP;
    INSERT INTO PELANGGAN (NAMA_PELANGGAN, NO_TELEPON)
    VALUES ('Uji DEFAULT', '089900000007')
    RETURNING ID_PELANGGAN INTO v_pelanggan;
    INSERT INTO KARYAWAN (NAMA_KARYAWAN, JABATAN, NO_TELEPON)
    VALUES ('Uji DEFAULT', 'Kasir', '089900000006')
    RETURNING ID_KARYAWAN INTO v_karyawan;
    INSERT INTO MENU (NAMA_MENU, KATEGORI, HARGA_SATUAN)
    VALUES ('Uji DEFAULT', 'KOPI', 1000)
    RETURNING ID_MENU INTO v_menu;
    INSERT INTO TRANSAKSI (ID_PELANGGAN, ID_KARYAWAN, METODE_BAYAR, TOTAL_BAYAR)
    VALUES (v_pelanggan, v_karyawan, 'TUNAI', 0);

    SELECT POIN_LOYALITAS, TANGGAL_DAFTAR
    INTO v_poin, v_tanggal
    FROM PELANGGAN
    WHERE ID_PELANGGAN = v_pelanggan;
    SELECT STATUS_AKTIF INTO v_status_karyawan
    FROM KARYAWAN
    WHERE ID_KARYAWAN = v_karyawan;
    SELECT STATUS_TERSEDIA INTO v_status_menu
    FROM MENU
    WHERE ID_MENU = v_menu;
    SELECT WAKTU_TRANSAKSI INTO v_waktu
    FROM TRANSAKSI
    WHERE ID_PELANGGAN = v_pelanggan;

    IF v_poin = 0
       AND v_tanggal IS NOT NULL
       AND v_status_karyawan = 'AKTIF'
       AND v_status_menu = 'TERSEDIA'
       AND v_waktu >= v_mulai THEN
        DBMS_OUTPUT.PUT_LINE('LULUS: DEFAULT pelanggan, karyawan, menu, transaksi terisi.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('GAGAL: satu atau lebih nilai DEFAULT tidak sesuai.');
    END IF;
    ROLLBACK TO uji_default;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO uji_default;
        DBMS_OUTPUT.PUT_LINE('GAGAL: uji DEFAULT: ' || SQLERRM);
END;
/

-- ---------------------------------------------------------------------
-- 6. Validasi data seed dan hubungan antartabel.
-- ---------------------------------------------------------------------

-- Harapan hitungan sesuai komentar 02_insert_data.sql.
SELECT 'PELANGGAN' AS TABEL, COUNT(*) AS JUMLAH_BARIS FROM PELANGGAN
UNION ALL SELECT 'KARYAWAN', COUNT(*) FROM KARYAWAN
UNION ALL SELECT 'MENU', COUNT(*) FROM MENU
UNION ALL SELECT 'BAHAN_BAKU', COUNT(*) FROM BAHAN_BAKU
UNION ALL SELECT 'TRANSAKSI', COUNT(*) FROM TRANSAKSI
UNION ALL SELECT 'DETAIL_TRANSAKSI', COUNT(*) FROM DETAIL_TRANSAKSI
UNION ALL SELECT 'KOMPOSISI_MENU', COUNT(*) FROM KOMPOSISI_MENU;
-- Harapan: 6 pelanggan, 5 karyawan, 10 menu, 11 bahan baku,
--          12 transaksi, 21 detail transaksi, 21 komposisi menu.

-- Setiap query orphan berikut harus menghasilkan 0 baris.
SELECT d.ID_DETAIL, d.ID_TRANSAKSI
FROM DETAIL_TRANSAKSI d
LEFT JOIN TRANSAKSI t ON t.ID_TRANSAKSI = d.ID_TRANSAKSI
WHERE t.ID_TRANSAKSI IS NULL;

SELECT d.ID_DETAIL, d.ID_MENU
FROM DETAIL_TRANSAKSI d
LEFT JOIN MENU m ON m.ID_MENU = d.ID_MENU
WHERE m.ID_MENU IS NULL;

SELECT t.ID_TRANSAKSI, t.ID_PELANGGAN
FROM TRANSAKSI t
LEFT JOIN PELANGGAN p ON p.ID_PELANGGAN = t.ID_PELANGGAN
WHERE t.ID_PELANGGAN IS NOT NULL
  AND p.ID_PELANGGAN IS NULL;

SELECT t.ID_TRANSAKSI, t.ID_KARYAWAN
FROM TRANSAKSI t
LEFT JOIN KARYAWAN k ON k.ID_KARYAWAN = t.ID_KARYAWAN
WHERE k.ID_KARYAWAN IS NULL;

SELECT km.ID_KOMPOSISI
FROM KOMPOSISI_MENU km
LEFT JOIN MENU m ON m.ID_MENU = km.ID_MENU
WHERE m.ID_MENU IS NULL;

SELECT km.ID_KOMPOSISI
FROM KOMPOSISI_MENU km
LEFT JOIN BAHAN_BAKU b ON b.ID_BAHAN = km.ID_BAHAN
WHERE b.ID_BAHAN IS NULL;

-- Harapan seluruh query subtotal ini tidak menghasilkan baris.
SELECT ID_DETAIL, ID_TRANSAKSI, JUMLAH_BELI,
       HARGA_SAAT_TRANSAKSI, SUBTOTAL
FROM DETAIL_TRANSAKSI
WHERE SUBTOTAL <> JUMLAH_BELI * HARGA_SAAT_TRANSAKSI;

-- Harapan: tidak ada baris bila header total sama dengan jumlah detail.
SELECT t.ID_TRANSAKSI, t.TOTAL_BAYAR,
       NVL(SUM(d.SUBTOTAL), 0) AS JUMLAH_SUBTOTAL
FROM TRANSAKSI t
LEFT JOIN DETAIL_TRANSAKSI d ON d.ID_TRANSAKSI = t.ID_TRANSAKSI
GROUP BY t.ID_TRANSAKSI, t.TOTAL_BAYAR
HAVING t.TOTAL_BAYAR <> NVL(SUM(d.SUBTOTAL), 0);

-- Menemukan transaksi tanpa detail; hasil saat ini harus kosong.
-- Catatan: FK biasa tidak dapat memaksa minimal satu detail per transaksi.
SELECT t.ID_TRANSAKSI
FROM TRANSAKSI t
LEFT JOIN DETAIL_TRANSAKSI d ON d.ID_TRANSAKSI = t.ID_TRANSAKSI
WHERE d.ID_DETAIL IS NULL;

-- Menemukan menu tanpa komposisi; hasil saat ini harus kosong.
-- Catatan: FK biasa tidak dapat memaksa minimal satu komposisi per menu.
SELECT m.ID_MENU, m.NAMA_MENU
FROM MENU m
LEFT JOIN KOMPOSISI_MENU km ON km.ID_MENU = m.ID_MENU
WHERE km.ID_KOMPOSISI IS NULL;

-- ---------------------------------------------------------------------
-- 7. Pemeriksaan contoh query dan hasil yang mudah diverifikasi.
-- ---------------------------------------------------------------------

-- Harapan: 5 menu kategori KOPI.
SELECT ID_MENU, NAMA_MENU, HARGA_SATUAN
FROM MENU
WHERE KATEGORI = 'KOPI'
ORDER BY ID_MENU;

-- Harapan: satu baris, Bubuk Matcha (stok 400, minimum 500).
SELECT ID_BAHAN, NAMA_BAHAN, STOK_TERSEDIA, BATAS_MINIMUM
FROM BAHAN_BAKU
WHERE STOK_TERSEDIA < BATAS_MINIMUM;

-- Harapan: transaksi walk-in (empat transaksi dengan ID_PELANGGAN NULL),
-- tetap muncul dengan label Pelanggan umum.
SELECT t.ID_TRANSAKSI,
       NVL(p.NAMA_PELANGGAN, 'Pelanggan umum') AS NAMA_PELANGGAN,
       k.NAMA_KARYAWAN, t.TOTAL_BAYAR
FROM TRANSAKSI t
LEFT JOIN PELANGGAN p ON p.ID_PELANGGAN = t.ID_PELANGGAN
JOIN KARYAWAN k ON k.ID_KARYAWAN = t.ID_KARYAWAN
WHERE t.ID_PELANGGAN IS NULL
ORDER BY t.ID_TRANSAKSI;

-- Contoh transaksi 1: dua baris detail dan total 64.000.
SELECT d.ID_TRANSAKSI, m.NAMA_MENU, d.JUMLAH_BELI, d.SUBTOTAL
FROM DETAIL_TRANSAKSI d
JOIN MENU m ON m.ID_MENU = d.ID_MENU
WHERE d.ID_TRANSAKSI = 1
ORDER BY d.ID_DETAIL;

-- Harapan: Budi Santoso memiliki poin 129 dari transaksi 1 dan 7
-- (64.000 + 65.000 = 129.000; aturan dummy 1 poin per Rp1.000).
SELECT p.ID_PELANGGAN, p.NAMA_PELANGGAN, p.POIN_LOYALITAS,
       SUM(t.TOTAL_BAYAR) AS TOTAL_BELANJA
FROM PELANGGAN p
JOIN TRANSAKSI t ON t.ID_PELANGGAN = p.ID_PELANGGAN
WHERE p.ID_PELANGGAN = 1
GROUP BY p.ID_PELANGGAN, p.NAMA_PELANGGAN, p.POIN_LOYALITAS;
