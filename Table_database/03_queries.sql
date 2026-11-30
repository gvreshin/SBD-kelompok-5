-- =====================================================================
-- 03_queries.sql
-- Proyek : Sistem Kasir & Inventaris Kedai Kopi (Kedai Nusantara)
-- DBMS   : Oracle Database
-- Prasyarat: Jalankan 01_create_tables.sql dan 02_insert_data.sql.
-- Catatan: Perintah UPDATE/DELETE di bagian bawah adalah contoh berparameter;
--          tinjau nilai bind dan hasilnya sebelum COMMIT.
-- =====================================================================

-- ---------------------------------------------------------------------
-- A. SELECT
-- ---------------------------------------------------------------------

-- A1. Menampilkan seluruh pelanggan terdaftar.
SELECT ID_PELANGGAN, NAMA_PELANGGAN, NO_TELEPON, EMAIL,
       POIN_LOYALITAS, TANGGAL_DAFTAR
FROM PELANGGAN
ORDER BY ID_PELANGGAN;

-- A2. Menampilkan seluruh karyawan.
SELECT ID_KARYAWAN, NAMA_KARYAWAN, JABATAN, NO_TELEPON, STATUS_AKTIF
FROM KARYAWAN
ORDER BY ID_KARYAWAN;

-- A3. Menampilkan seluruh menu.
SELECT ID_MENU, NAMA_MENU, KATEGORI, HARGA_SATUAN, STATUS_TERSEDIA
FROM MENU
ORDER BY ID_MENU;

-- A4. Menampilkan seluruh bahan baku.
SELECT ID_BAHAN, NAMA_BAHAN, SATUAN_UKUR, STOK_TERSEDIA, BATAS_MINIMUM
FROM BAHAN_BAKU
ORDER BY ID_BAHAN;

-- A5. Menampilkan transaksi. ID_PELANGGAN NULL berarti pembeli non-member.
SELECT ID_TRANSAKSI, ID_PELANGGAN, ID_KARYAWAN, WAKTU_TRANSAKSI,
       METODE_BAYAR, TOTAL_BAYAR, CATATAN_PESANAN
FROM TRANSAKSI
ORDER BY WAKTU_TRANSAKSI, ID_TRANSAKSI;

-- A6. Menampilkan menu dalam kategori tertentu (contoh: KOPI).
SELECT ID_MENU, NAMA_MENU, KATEGORI, HARGA_SATUAN, STATUS_TERSEDIA
FROM MENU
WHERE KATEGORI = 'KOPI'
ORDER BY NAMA_MENU;

-- A7. Menampilkan bahan baku yang stoknya di bawah batas minimum.
SELECT ID_BAHAN, NAMA_BAHAN, STOK_TERSEDIA, BATAS_MINIMUM, SATUAN_UKUR
FROM BAHAN_BAKU
WHERE STOK_TERSEDIA < BATAS_MINIMUM
ORDER BY NAMA_BAHAN;

-- ---------------------------------------------------------------------
-- B. JOIN
-- ---------------------------------------------------------------------

-- B1. Transaksi beserta pelanggan dan karyawan. LEFT JOIN pelanggan
--     mempertahankan transaksi walk-in yang ID_PELANGGAN-nya NULL.
SELECT t.ID_TRANSAKSI, t.WAKTU_TRANSAKSI,
       NVL(p.NAMA_PELANGGAN, 'Pelanggan umum') AS NAMA_PELANGGAN,
       k.NAMA_KARYAWAN, t.METODE_BAYAR, t.TOTAL_BAYAR
FROM TRANSAKSI t
LEFT JOIN PELANGGAN p ON p.ID_PELANGGAN = t.ID_PELANGGAN
INNER JOIN KARYAWAN k ON k.ID_KARYAWAN = t.ID_KARYAWAN
ORDER BY t.ID_TRANSAKSI;

-- B2. Rincian transaksi dengan nama menu, jumlah, harga saat transaksi,
--     dan subtotal untuk semua transaksi.
SELECT d.ID_TRANSAKSI, d.ID_DETAIL, m.NAMA_MENU, d.JUMLAH_BELI,
       d.HARGA_SAAT_TRANSAKSI, d.SUBTOTAL
FROM DETAIL_TRANSAKSI d
INNER JOIN MENU m ON m.ID_MENU = d.ID_MENU
ORDER BY d.ID_TRANSAKSI, d.ID_DETAIL;

-- B3. Daftar menu beserta bahan resep. LEFT JOIN menampilkan menu meskipun
--     belum memiliki baris komposisi.
SELECT m.ID_MENU, m.NAMA_MENU, b.NAMA_BAHAN, km.TAKARAN_PAKAI,
       b.SATUAN_UKUR
FROM MENU m
LEFT JOIN KOMPOSISI_MENU km ON km.ID_MENU = m.ID_MENU
LEFT JOIN BAHAN_BAKU b ON b.ID_BAHAN = km.ID_BAHAN
ORDER BY m.ID_MENU, b.NAMA_BAHAN;

-- B4. Seluruh detail pembelian dalam satu transaksi.
--     SQL Developer akan meminta nilai bind :id_transaksi.
SELECT d.ID_TRANSAKSI, m.NAMA_MENU, d.JUMLAH_BELI,
       d.HARGA_SAAT_TRANSAKSI, d.SUBTOTAL
FROM DETAIL_TRANSAKSI d
INNER JOIN MENU m ON m.ID_MENU = d.ID_MENU
WHERE d.ID_TRANSAKSI = :id_transaksi
ORDER BY d.ID_DETAIL;

-- B5. Rekonsiliasi total header transaksi terhadap jumlah subtotal detail.
--     Hasil yang diharapkan: tidak ada baris.
SELECT t.ID_TRANSAKSI, t.TOTAL_BAYAR,
       NVL(SUM(d.SUBTOTAL), 0) AS JUMLAH_SUBTOTAL
FROM TRANSAKSI t
LEFT JOIN DETAIL_TRANSAKSI d ON d.ID_TRANSAKSI = t.ID_TRANSAKSI
GROUP BY t.ID_TRANSAKSI, t.TOTAL_BAYAR
HAVING t.TOTAL_BAYAR <> NVL(SUM(d.SUBTOTAL), 0)
ORDER BY t.ID_TRANSAKSI;

-- ---------------------------------------------------------------------
-- C. UPDATE
-- ---------------------------------------------------------------------
-- Contoh di bawah memakai bind variables. Periksa baris yang berubah
-- sebelum COMMIT; gunakan ROLLBACK jika perubahan hanya untuk latihan.

-- C1. Memperbarui harga menu yang dipilih.
-- Jalankan hanya setelah meninjau ID dan nilai bind:
-- UPDATE MENU
-- SET HARGA_SATUAN = :harga_baru
-- WHERE ID_MENU = :id_menu;

-- C2. Memperbarui stok bahan baku yang dipilih.
-- UPDATE BAHAN_BAKU
-- SET STOK_TERSEDIA = :stok_baru
-- WHERE ID_BAHAN = :id_bahan;

-- C3. Mengubah status ketersediaan menu. Nilai yang diterima: TERSEDIA/HABIS.
-- UPDATE MENU
-- SET STATUS_TERSEDIA = :status_baru
-- WHERE ID_MENU = :id_menu;

-- C4. Memperbarui poin loyalitas pelanggan.
-- UPDATE PELANGGAN
-- SET POIN_LOYALITAS = :poin_baru
-- WHERE ID_PELANGGAN = :id_pelanggan;

-- ---------------------------------------------------------------------
-- D. DELETE (contoh aman, tidak dijalankan otomatis)
-- ---------------------------------------------------------------------
-- Jangan menghapus data dummy atau data operasional. Gunakan hanya ID
-- transaksi uji yang memang dibuat khusus untuk pengujian.
-- Karena tidak ada ON DELETE CASCADE, hapus tabel anak lebih dahulu:
--
-- SAVEPOINT sebelum_hapus_transaksi_uji;
-- DELETE FROM DETAIL_TRANSAKSI
-- WHERE ID_TRANSAKSI = :id_transaksi_uji;
-- DELETE FROM TRANSAKSI
-- WHERE ID_TRANSAKSI = :id_transaksi_uji;
-- -- Verifikasi lalu gunakan salah satu:
-- ROLLBACK TO sebelum_hapus_transaksi_uji;
-- -- COMMIT; -- hanya jika benar-benar ingin menghapus transaksi uji.
--
-- Urutan umum penghapusan:
-- * Transaksi: DETAIL_TRANSAKSI dahulu, lalu TRANSAKSI.
-- * Menu: DETAIL_TRANSAKSI dan KOMPOSISI_MENU dahulu, lalu MENU.
-- * Bahan baku: KOMPOSISI_MENU dahulu, lalu BAHAN_BAKU.
-- * Pelanggan/karyawan: TRANSAKSI yang merujuknya dahulu, lalu induknya.
-- Hapus master hanya bila memang data uji dan tidak lagi diperlukan.
