-- Bukti Struktur
SELECT current_database() AS database, COUNT(DISTINCT table_name) AS jumlah_tabel, COUNT(*) AS jumlah_kolom FROM information_schema.columns WHERE table_schema='public';

-- Bukti Isi Tabel
SELECT tabel, jumlah, SUM(jumlah) OVER () AS total_baris FROM (
SELECT 'AKUN_PENGGUNA' AS tabel, COUNT(*) AS jumlah FROM AKUN_PENGGUNA
UNION ALL
SELECT 'MAHASISWA' AS tabel, COUNT(*) AS jumlah FROM MAHASISWA
UNION ALL
SELECT 'PIMPINAN_KAMPUS' AS tabel, COUNT(*) AS jumlah FROM PIMPINAN_KAMPUS
UNION ALL
SELECT 'ORMAWA_EKSEKUTIF_PKU' AS tabel, COUNT(*) AS jumlah FROM ORMAWA_EKSEKUTIF_PKU
UNION ALL
SELECT 'BIRO_DEPARTEMEN' AS tabel, COUNT(*) AS jumlah FROM BIRO_DEPARTEMEN
UNION ALL
SELECT 'KEPENGURUSAN' AS tabel, COUNT(*) AS jumlah FROM KEPENGURUSAN
UNION ALL
SELECT 'SURAT_PENGAJUAN' AS tabel, COUNT(*) AS jumlah FROM SURAT_PENGAJUAN
UNION ALL
SELECT 'JEJAK_PERSETUJUAN_PIMPINAN' AS tabel, COUNT(*) AS jumlah FROM JEJAK_PERSETUJUAN_PIMPINAN
UNION ALL
SELECT 'LOKASI' AS tabel, COUNT(*) AS jumlah FROM LOKASI
UNION ALL
SELECT 'JADWAL_SESI' AS tabel, COUNT(*) AS jumlah FROM JADWAL_SESI
UNION ALL
SELECT 'BARANG_FASILITAS' AS tabel, COUNT(*) AS jumlah FROM BARANG_FASILITAS
UNION ALL
SELECT 'KERANJANG_PINJAM_BARANG' AS tabel, COUNT(*) AS jumlah FROM KERANJANG_PINJAM_BARANG
) t ORDER BY tabel;

-- Query Mission Objectives Fase 3 (17 query)

-- Menampilkan data identitas mahasiswa dan akun pengguna
SELECT a.ID_Pengguna, a.Nama_Lengkap, m.NIM, m.Program_Studi,
       m.Angkatan, a.Email_SSO_Kampus, m.No_HP
FROM AKUN_PENGGUNA a
JOIN MAHASISWA m ON a.ID_Pengguna = m.ID_Pengguna
ORDER BY m.NIM;


-- Menampilkan data pimpinan kampus dan jabatan struktural
-- Menampilkan identitas pimpinan, jabatan, dan atasan langsung. LEFT JOIN mempertahankan pimpinan tertinggi yang tidak mempunyai atasan.
SELECT a.ID_Pengguna, a.Nama_Lengkap, p.NIP,
       p.Jabatan_Struktural, a.Email_SSO_Kampus, p.ID_Atasan,
       atasan.Nama_Lengkap AS Nama_Atasan
FROM AKUN_PENGGUNA a
JOIN PIMPINAN_KAMPUS p ON a.ID_Pengguna = p.ID_Pengguna
LEFT JOIN PIMPINAN_KAMPUS pa ON p.ID_Atasan = pa.ID_Pengguna
LEFT JOIN AKUN_PENGGUNA atasan ON pa.ID_Pengguna = atasan.ID_Pengguna
ORDER BY a.Nama_Lengkap;

-- Menampilkan struktur organisasi dan biro/departemen
-- Menampilkan setiap Ormawa beserta biro/departemen di bawahnya, sesuai relasi 1:N antara ORMAWA_EKSEKUTIF_PKU dan BIRO_DEPARTEMEN.
SELECT o.ID_Ormawa, o.Nama_Kabinet, o.Periode_Kepengurusan,
       b.ID_Biro, b.Nama_Biro, b.Kategori
FROM ORMAWA_EKSEKUTIF_PKU o
JOIN BIRO_DEPARTEMEN b ON o.ID_Ormawa = b.ID_Ormawa
ORDER BY o.ID_Ormawa, b.ID_Biro;

-- Menampilkan data kepengurusan Ormawa
-- Menampilkan nama, jabatan, dan biro setiap pengurus beserta Ormawanya, diurutkan menurut biro lalu nama anggota. Karena ID_Pengguna bersifat UNIQUE, satu mahasiswa hanya muncul satu kali.
SELECT o.Nama_Kabinet, b.Nama_Biro, a.Nama_Lengkap,
       m.NIM, k.Jabatan_Ormawa
FROM KEPENGURUSAN k
JOIN BIRO_DEPARTEMEN b ON k.ID_Ormawa = b.ID_Ormawa
                      AND k.ID_Biro = b.ID_Biro
JOIN ORMAWA_EKSEKUTIF_PKU o ON b.ID_Ormawa = o.ID_Ormawa
JOIN MAHASISWA m ON k.ID_Pengguna = m.ID_Pengguna
JOIN AKUN_PENGGUNA a ON m.ID_Pengguna = a.ID_Pengguna
ORDER BY b.Nama_Biro, a.Nama_Lengkap;

-- Menampilkan data pengajuan peminjaman beserta statusnya
-- Menampilkan setiap surat pengajuan beserta pembuatnya, Ormawa, biro asal, dan status akhirnya.
SELECT s.No_Surat, s.Nama_Kegiatan, s.Perihal_Surat,
       a.Nama_Lengkap AS Pengaju, o.Nama_Kabinet,
       b.Nama_Biro, s.Estimasi_Peserta,
       s.Tgl_Pengajuan, s.Status_Akhir
FROM SURAT_PENGAJUAN s
JOIN KEPENGURUSAN k ON s.ID_Ormawa = k.ID_Ormawa
                   AND s.ID_Biro = k.ID_Biro
                   AND s.ID_Kepengurusan = k.ID_Kepengurusan
JOIN MAHASISWA m ON k.ID_Pengguna = m.ID_Pengguna
JOIN AKUN_PENGGUNA a ON m.ID_Pengguna = a.ID_Pengguna
JOIN BIRO_DEPARTEMEN b ON k.ID_Ormawa = b.ID_Ormawa
                      AND k.ID_Biro = b.ID_Biro
JOIN ORMAWA_EKSEKUTIF_PKU o ON b.ID_Ormawa = o.ID_Ormawa
ORDER BY s.Tgl_Pengajuan, s.No_Surat;

-- Menampilkan riwayat persetujuan atau penolakan pengajuan
-- Menampilkan riwayat verifikasi termasuk identitas, jabatan, tahap disposisi, waktu, keputusan dan catatan.
SELECT j.ID_Jejak, j.No_Surat, s.Nama_Kegiatan,
       j.Tahap_Disposisi, a.Nama_Lengkap AS Verifikator,
       p.Jabatan_Struktural, j.Tgl_Waktu_Klik,
       j.Status_Verifikasi, j.Catatan_Revisi
FROM JEJAK_PERSETUJUAN_PIMPINAN j
JOIN SURAT_PENGAJUAN s ON j.No_Surat = s.No_Surat
JOIN PIMPINAN_KAMPUS p ON j.ID_Pengguna = p.ID_Pengguna
JOIN AKUN_PENGGUNA a ON p.ID_Pengguna = a.ID_Pengguna
ORDER BY j.Tgl_Waktu_Klik DESC, j.ID_Jejak;

-- Menampilkan daftar pengajuan yang memerlukan verifikasi pimpinan
-- Menampilkan antrean pengajuan dan verifikasi terakhir (jika ada); NULL berarti belum tercatat verifikasi. Ini bukan penugasan otomatis kepada pimpinan tertentu.
SELECT s.No_Surat, s.Nama_Kegiatan, o.Nama_Kabinet,
       s.Tgl_Pengajuan, s.Status_Akhir,
       j.Tahap_Disposisi AS Tahap_Terakhir,
       j.Status_Verifikasi AS Verifikasi_Terakhir,
       a.Nama_Lengkap AS Verifikator_Terakhir
FROM SURAT_PENGAJUAN s
JOIN ORMAWA_EKSEKUTIF_PKU o ON s.ID_Ormawa = o.ID_Ormawa
LEFT JOIN JEJAK_PERSETUJUAN_PIMPINAN j
ON s.No_Surat = j.No_Surat
AND j.ID_Jejak = (
    SELECT j2.ID_Jejak
    FROM JEJAK_PERSETUJUAN_PIMPINAN j2
    WHERE j2.No_Surat = s.No_Surat
    ORDER BY j2.Tgl_Waktu_Klik DESC, j2.ID_Jejak DESC
    LIMIT 1
)
LEFT JOIN AKUN_PENGGUNA a ON j.ID_Pengguna = a.ID_Pengguna
WHERE s.Status_Akhir = 'Diajukan'
ORDER BY s.Tgl_Pengajuan, s.No_Surat;

-- Menampilkan daftar ruangan beserta kapasitas dan lokasinya
-- Menampilkan seluruh ruangan/lokasi yang dapat dipinjam beserta kawasan dan kapasitasnya.
SELECT Kode_Lokasi, Nama_Tempat, Kawasan, Kapasitas_Orang
FROM LOKASI
ORDER BY Kawasan, Nama_Tempat;

-- Menampilkan ketersediaan ruangan berdasarkan tanggal dan waktu
-- Menampilkan ruangan yang kosong pada 10 Maret 2023 pukul 09:00-11:00. Ruangan dianggap bentrok bila ada sesi dari surat berstatus Diajukan atau Disetujui dengan waktu yang tumpang tindih. Query ini mendukung aturan bisnis anti-bentrok jadwal.
SELECT l.Kode_Lokasi, l.Nama_Tempat, l.Kawasan, l.Kapasitas_Orang
FROM LOKASI l
WHERE NOT EXISTS (
    SELECT 1
    FROM JADWAL_SESI j
    JOIN SURAT_PENGAJUAN s ON j.No_Surat = s.No_Surat
    WHERE j.Kode_Lokasi = l.Kode_Lokasi
      AND j.Tgl_Pelaksanaan = '2023-03-10'
      AND j.Jam_Mulai < '11:00:00'
      AND j.Jam_Selesai > '09:00:00'
      AND s.Status_Akhir IN ('Diajukan', 'Disetujui')
)
ORDER BY l.Nama_Tempat;

-- Menampilkan jadwal peminjaman ruangan
-- Menampilkan seluruh sesi peminjaman beserta ruangan, kegiatan, Ormawa, dan status suratnya, diurutkan menurut tanggal dan jam.
SELECT j.Tgl_Pelaksanaan, j.Jam_Mulai, j.Jam_Selesai,
       l.Nama_Tempat, s.Nama_Kegiatan, o.Nama_Kabinet,
       s.Status_Akhir
FROM JADWAL_SESI j
JOIN LOKASI l ON j.Kode_Lokasi = l.Kode_Lokasi
JOIN SURAT_PENGAJUAN s ON j.No_Surat = s.No_Surat
JOIN ORMAWA_EKSEKUTIF_PKU o ON s.ID_Ormawa = o.ID_Ormawa
ORDER BY j.Tgl_Pelaksanaan, j.Jam_Mulai, l.Nama_Tempat;

-- Menampilkan daftar barang/fasilitas beserta stok tersedia
-- Menampilkan seluruh barang/fasilitas penunjang beserta stoknya.
SELECT Kode_Barang, Nama_Barang, Stok_Tersedia
FROM BARANG_FASILITAS
ORDER BY Nama_Barang;

-- Menampilkan jumlah barang/fasilitas yang dipinjam
-- Menghitung total unit tiap barang yang dipinjam pada 10 Maret 2023 dari pengajuan aktif (Diajukan atau Disetujui). Subquery IN dipakai agar surat yang punya beberapa sesi di hari yang sama tidak terhitung ganda.
SELECT b.Kode_Barang, b.Nama_Barang,
       SUM(k.Jumlah_Dipinjam) AS Total_Dipinjam
FROM KERANJANG_PINJAM_BARANG k
JOIN BARANG_FASILITAS b ON k.Kode_Barang = b.Kode_Barang
WHERE k.No_Surat IN (
        SELECT No_Surat FROM JADWAL_SESI
        WHERE Tgl_Pelaksanaan = '2023-03-10')
  AND k.No_Surat IN (
        SELECT No_Surat FROM SURAT_PENGAJUAN
        WHERE Status_Akhir IN ('Diajukan', 'Disetujui'))
GROUP BY b.Kode_Barang, b.Nama_Barang
ORDER BY Total_Dipinjam DESC;

-- Menampilkan sisa stok barang/fasilitas
-- Menghitung sisa stok per barang pada 10 Maret 2023 (stok dikurangi total pinjaman aktif hari itu). Barang yang tidak dipinjam tetap tampil dengan Dipinjam = 0. Query ini mendukung aturan bahwa pinjaman tidak boleh melebihi stok.
SELECT b.Kode_Barang, b.Nama_Barang, b.Stok_Tersedia,
       COALESCE(p.Total_Dipinjam, 0) AS Dipinjam,
       b.Stok_Tersedia - COALESCE(p.Total_Dipinjam, 0) AS Sisa_Stok
FROM BARANG_FASILITAS b
LEFT JOIN (
    SELECT k.Kode_Barang, SUM(k.Jumlah_Dipinjam) AS Total_Dipinjam
    FROM KERANJANG_PINJAM_BARANG k
    WHERE k.No_Surat IN (
            SELECT No_Surat FROM JADWAL_SESI
            WHERE Tgl_Pelaksanaan = '2023-03-10')
      AND k.No_Surat IN (
            SELECT No_Surat FROM SURAT_PENGAJUAN
            WHERE Status_Akhir IN ('Diajukan', 'Disetujui'))
    GROUP BY k.Kode_Barang
) p ON b.Kode_Barang = p.Kode_Barang
ORDER BY Sisa_Stok;

-- Menampilkan rekapitulasi statistik penggunaan ruangan
-- Menghitung jumlah sesi dan jumlah pengajuan yang disetujui pada tiap ruangan dalam periode 2023-2024. Ruangan yang tidak terpakai tetap tampil dengan nilai 0.
SELECT l.Kode_Lokasi, l.Nama_Tempat,
       COUNT(x.ID_Sesi) AS Total_Sesi,
       COUNT(DISTINCT x.No_Surat) AS Total_Pengajuan
FROM LOKASI l
LEFT JOIN (
    SELECT j.Kode_Lokasi, j.No_Surat, j.ID_Sesi
    FROM JADWAL_SESI j
    JOIN SURAT_PENGAJUAN s ON j.No_Surat = s.No_Surat
    WHERE s.Status_Akhir = 'Disetujui'
      AND j.Tgl_Pelaksanaan BETWEEN '2023-01-01' AND '2024-12-31'
) x ON l.Kode_Lokasi = x.Kode_Lokasi
GROUP BY l.Kode_Lokasi, l.Nama_Tempat
ORDER BY Total_Sesi DESC, l.Nama_Tempat;

-- Menampilkan rekapitulasi peminjaman barang/fasilitas
-- Merekap jumlah surat berbeda dan total unit dari pengajuan disetujui; barang yang tidak pernah dipinjam tetap tampil.
SELECT b.Kode_Barang, b.Nama_Barang,
       COUNT(DISTINCT k.No_Surat) AS Jumlah_Pengajuan,
       COALESCE(SUM(k.Jumlah_Dipinjam), 0) AS Total_Unit_Dipinjam
FROM BARANG_FASILITAS b
LEFT JOIN (
    SELECT kp.Kode_Barang, kp.No_Surat, kp.Jumlah_Dipinjam
    FROM KERANJANG_PINJAM_BARANG kp
    JOIN SURAT_PENGAJUAN s ON kp.No_Surat = s.No_Surat
    WHERE s.Status_Akhir = 'Disetujui'
) k ON b.Kode_Barang = k.Kode_Barang
GROUP BY b.Kode_Barang, b.Nama_Barang
ORDER BY Total_Unit_Dipinjam DESC, b.Nama_Barang;

-- Menampilkan riwayat persetujuan dan penolakan pengajuan
-- Merekap jumlah pengajuan per Ormawa menurut status akhirnya (disetujui, ditolak, diajukan, draf). Kolom Disetujui sekaligus menjawab kebutuhan transaksi tahap 1 tentang total pengajuan disetujui per Ormawa. Rincian per surat ada di 4.2.2.
SELECT o.ID_Ormawa, o.Nama_Kabinet,
       SUM(CASE WHEN s.Status_Akhir = 'Disetujui' THEN 1 ELSE 0 END) AS Disetujui,
       SUM(CASE WHEN s.Status_Akhir = 'Ditolak'   THEN 1 ELSE 0 END) AS Ditolak,
       SUM(CASE WHEN s.Status_Akhir = 'Diajukan'  THEN 1 ELSE 0 END) AS Diajukan,
       SUM(CASE WHEN s.Status_Akhir = 'Draf'      THEN 1 ELSE 0 END) AS Draf,
       COUNT(s.No_Surat) AS Total_Pengajuan
FROM ORMAWA_EKSEKUTIF_PKU o
LEFT JOIN SURAT_PENGAJUAN s ON o.ID_Ormawa = s.ID_Ormawa
GROUP BY o.ID_Ormawa, o.Nama_Kabinet
ORDER BY Disetujui DESC, o.ID_Ormawa;

-- Menampilkan data utilisasi untuk evaluasi efisiensi aset kampus
-- Menghitung rata-rata estimasi peserta dibanding kapasitas tiap lokasi pada sesi yang disetujui. Rasio merupakan proyeksi keterisian, bukan bukti kehadiran aktual.
SELECT l.Nama_Tempat, l.Kapasitas_Orang,
       COUNT(j.ID_Sesi) AS Total_Sesi,
       ROUND(AVG(s.Estimasi_Peserta), 1) AS Rata_Peserta,
       ROUND(AVG(s.Estimasi_Peserta * 100.0 / l.Kapasitas_Orang), 2) AS Rasio_Utilisasi_Persen
FROM LOKASI l
JOIN JADWAL_SESI j ON l.Kode_Lokasi = j.Kode_Lokasi
JOIN SURAT_PENGAJUAN s ON j.No_Surat = s.No_Surat
WHERE s.Status_Akhir = 'Disetujui'
GROUP BY l.Kode_Lokasi, l.Nama_Tempat, l.Kapasitas_Orang
ORDER BY Rasio_Utilisasi_Persen DESC, l.Nama_Tempat;