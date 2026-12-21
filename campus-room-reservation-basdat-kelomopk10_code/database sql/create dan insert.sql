BEGIN;

-- CREATE

-- CREATE AKUN_PENGGUNA
CREATE TABLE AKUN_PENGGUNA (
ID_Pengguna VARCHAR(10) PRIMARY KEY,
Nama_Lengkap VARCHAR(100) NOT NULL,
Email_SSO_Kampus VARCHAR(100) UNIQUE NOT NULL,
Kata_Sandi VARCHAR(255) NOT NULL
);

-- CREATE MAHASISWA
CREATE TABLE MAHASISWA (
ID_Pengguna VARCHAR(10) NOT NULL PRIMARY KEY,
NIM VARCHAR(15) NOT NULL UNIQUE,
Program_Studi VARCHAR(100) NOT NULL,
Angkatan SMALLINT NOT NULL,
No_HP VARCHAR(15),

FOREIGN KEY (ID_Pengguna)
REFERENCES AKUN_PENGGUNA(ID_Pengguna)
);

-- CREATE PIMPINAN_KAMPUS
CREATE TABLE PIMPINAN_KAMPUS (
ID_Pengguna VARCHAR(10) NOT NULL PRIMARY KEY,
NIP VARCHAR(20) NOT NULL UNIQUE,
Jabatan_Struktural VARCHAR(100) NOT NULL,
ID_Atasan VARCHAR(10),

FOREIGN KEY (ID_Pengguna) REFERENCES AKUN_PENGGUNA(ID_Pengguna),
FOREIGN KEY (ID_Atasan) REFERENCES PIMPINAN_KAMPUS(ID_Pengguna),
CHECK (ID_Atasan <> ID_Pengguna)
);

-- CREATE ORMAWA_EKSEKUTIF_PKU
CREATE TABLE ORMAWA_EKSEKUTIF_PKU (
ID_Ormawa VARCHAR(10) NOT NULL PRIMARY KEY,
Periode_Kepengurusan VARCHAR(20) NOT NULL,
Nama_Kabinet VARCHAR(100) NOT NULL
);

-- CREATE BIRO_DEPARTEMEN
CREATE TABLE BIRO_DEPARTEMEN (
ID_Ormawa VARCHAR(10) NOT NULL,
ID_Biro VARCHAR(10) NOT NULL,
Nama_Biro VARCHAR(100) NOT NULL,
Kategori VARCHAR(30) NOT NULL,

PRIMARY KEY (ID_Ormawa, ID_Biro),

FOREIGN KEY (ID_Ormawa)
REFERENCES ORMAWA_EKSEKUTIF_PKU(ID_Ormawa)
);

-- CREATE KEPENGURUSAN
CREATE TABLE KEPENGURUSAN (
ID_Ormawa VARCHAR(10) NOT NULL,
ID_Biro VARCHAR(10) NOT NULL,
ID_Kepengurusan VARCHAR(10) NOT NULL,
ID_Pengguna VARCHAR(10) NOT NULL UNIQUE,
Jabatan_Ormawa VARCHAR(100) NOT NULL,

PRIMARY KEY (ID_Ormawa, ID_Biro, ID_Kepengurusan),

FOREIGN KEY (ID_Ormawa, ID_Biro)
REFERENCES BIRO_DEPARTEMEN(ID_Ormawa, ID_Biro),

FOREIGN KEY (ID_Pengguna)
REFERENCES MAHASISWA(ID_Pengguna)
);

-- CREATE SURAT_PENGAJUAN
CREATE TABLE SURAT_PENGAJUAN (
No_Surat VARCHAR(20) NOT NULL PRIMARY KEY,
ID_Ormawa VARCHAR(10) NOT NULL,
ID_Biro VARCHAR(10) NOT NULL,
ID_Kepengurusan VARCHAR(10) NOT NULL,
Perihal_Surat VARCHAR(150) NOT NULL,
Nama_Kegiatan VARCHAR(150) NOT NULL,
Estimasi_Peserta INT NOT NULL CHECK (Estimasi_Peserta > 0),
Tgl_Pengajuan DATE NOT NULL,
Status_Akhir VARCHAR(20) NOT NULL
CHECK (Status_Akhir IN ('Draf', 'Diajukan', 'Disetujui', 'Ditolak')),

FOREIGN KEY (ID_Ormawa, ID_Biro, ID_Kepengurusan)
REFERENCES KEPENGURUSAN(ID_Ormawa, ID_Biro, ID_Kepengurusan)
);

-- CREATE JEJAK_PERSETUJUAN_PIMPINAN
CREATE TABLE JEJAK_PERSETUJUAN_PIMPINAN (
ID_Jejak VARCHAR(10) NOT NULL PRIMARY KEY,
No_Surat VARCHAR(20) NOT NULL,
ID_Pengguna VARCHAR(10) NOT NULL,
Tgl_Waktu_Klik TIMESTAMP NOT NULL,
Status_Verifikasi VARCHAR(20) NOT NULL CHECK (Status_Verifikasi IN ('ACC', 'Revisi', 'Ditolak')),
Catatan_Revisi TEXT,
Tahap_Disposisi SMALLINT NOT NULL CHECK (Tahap_Disposisi IN (1, 2)),

FOREIGN KEY (No_Surat) REFERENCES SURAT_PENGAJUAN(No_Surat) ON DELETE CASCADE,
FOREIGN KEY (ID_Pengguna) REFERENCES PIMPINAN_KAMPUS(ID_Pengguna)
);

-- CREATE LOKASI
CREATE TABLE LOKASI (
Kode_Lokasi VARCHAR(10) NOT NULL PRIMARY KEY,
Nama_Tempat VARCHAR(100) NOT NULL,
Kawasan VARCHAR(50) NOT NULL,
Kapasitas_Orang INT NOT NULL CHECK (Kapasitas_Orang > 0)
);

-- CREATE JADWAL_SESI
CREATE TABLE JADWAL_SESI (
No_Surat VARCHAR(20) NOT NULL,
ID_Sesi VARCHAR(10) NOT NULL,
Kode_Lokasi VARCHAR(10) NOT NULL,
Tgl_Pelaksanaan DATE NOT NULL,
Jam_Mulai TIME NOT NULL,
Jam_Selesai TIME NOT NULL CHECK (Jam_Selesai > Jam_Mulai),

PRIMARY KEY (No_Surat, ID_Sesi),

FOREIGN KEY (No_Surat)
REFERENCES SURAT_PENGAJUAN(No_Surat) ON DELETE CASCADE,

FOREIGN KEY (Kode_Lokasi)
REFERENCES LOKASI(Kode_Lokasi)
);

-- CREATE BARANG_FASILITAS
CREATE TABLE BARANG_FASILITAS (
Kode_Barang VARCHAR(10) NOT NULL PRIMARY KEY,
Nama_Barang VARCHAR(100) NOT NULL,
Stok_Tersedia INT NOT NULL CHECK (Stok_Tersedia >= 0)
);

-- CREATE KERANJANG_PINJAM_BARANG
CREATE TABLE KERANJANG_PINJAM_BARANG (
No_Surat VARCHAR(20) NOT NULL,
ID_Keranjang VARCHAR(10) NOT NULL,
Kode_Barang VARCHAR(10) NOT NULL,
Jumlah_Dipinjam INT NOT NULL CHECK (Jumlah_Dipinjam > 0),

PRIMARY KEY (No_Surat, ID_Keranjang),

FOREIGN KEY (No_Surat)
REFERENCES SURAT_PENGAJUAN(No_Surat) ON DELETE CASCADE,

FOREIGN KEY (Kode_Barang)
REFERENCES BARANG_FASILITAS(Kode_Barang)
);

-- INSERT

-- INSERT AKUN_PENGGUNA
INSERT INTO AKUN_PENGGUNA (ID_Pengguna, Nama_Lengkap, Email_SSO_Kampus, Kata_Sandi) VALUES
('M001', 'Andi Pratama', 'andi@kampus.example', 'dummy_m001'),
('M002', 'Budi Santoso', 'budi@kampus.example', 'dummy_m002'),
('M003', 'Citra Lestari', 'citra@kampus.example', 'dummy_m003'),
('M004', 'Dinda Putri', 'dinda@kampus.example', 'dummy_m004'),
('M005', 'Eka Saputra', 'eka@kampus.example', 'dummy_m005'),
('P001', 'Ahmad Hidayat', 'ahmad@kampus.example', 'dummy_p001'),
('P002', 'Siti Rahmawati', 'siti@kampus.example', 'dummy_p002'),
('P003', 'Bambang Setiawan', 'bambang@kampus.example', 'dummy_p003'),
('P004', 'Rina Kusuma', 'rina@kampus.example', 'dummy_p004'),
('P005', 'Dedi Kurniawan', 'dedi@kampus.example', 'dummy_p005');

-- INSERT MAHASISWA
INSERT INTO MAHASISWA (ID_Pengguna, NIM, Program_Studi, Angkatan, No_HP) VALUES
('M001', 'H540122001', 'Manajemen', 2022, '080000000001'),
('M002', 'G640123001', 'Ilmu Komputer', 2023, '080000000002'),
('M003', 'H340124001', 'Agribisnis', 2024, '080000000003'),
('M004', 'G140125001', 'Statistika dan Sains Data', 2025, '080000000004'),
('M005', 'F440126001', 'Teknik Sipil dan Lingkungan', 2026, '080000000005');

-- INSERT PIMPINAN_KAMPUS
INSERT INTO PIMPINAN_KAMPUS (ID_Pengguna, NIP, Jabatan_Struktural, ID_Atasan) VALUES
('P001', '198001012005011001', 'Rektor', NULL),
('P002', '198202022006012002', 'Wakil Rektor Bidang Pendidikan', 'P001'),
('P003', '198303032007011003', 'Direktur Kemahasiswaan', 'P002'),
('P004', '198404042008012004', 'Direktur PKU', 'P002'),
('P005', '198505052009011005', 'Wakil Direktur PKU', 'P004');

-- INSERT ORMAWA_EKSEKUTIF_PKU
INSERT INTO ORMAWA_EKSEKUTIF_PKU (ID_Ormawa, Periode_Kepengurusan, Nama_Kabinet) VALUES
('O001', '2022/2023', 'Kabinet Sinergi'),
('O002', '2023/2024', 'Kabinet Harmoni'),
('O003', '2024/2025', 'Kabinet Aksara'),
('O004', '2025/2026', 'Kabinet Cakrawala'),
('O005', '2026/2027', 'Kabinet Kolaborasi');

-- INSERT BIRO_DEPARTEMEN
INSERT INTO BIRO_DEPARTEMEN (ID_Ormawa, ID_Biro, Nama_Biro, Kategori) VALUES
('O001', 'B001', 'Sekretariat', 'Biro'),
('O002', 'B002', 'Pengembangan Sumber Daya Mahasiswa', 'Departemen'),
('O003', 'B003', 'Seni dan Budaya', 'Departemen'),
('O004', 'B004', 'Sosial Masyarakat', 'Departemen'),
('O005', 'B005', 'Kajian Strategis', 'Departemen');

-- INSERT KEPENGURUSAN
INSERT INTO KEPENGURUSAN (ID_Ormawa, ID_Biro, ID_Kepengurusan, ID_Pengguna, Jabatan_Ormawa) VALUES
('O001', 'B001', 'K001', 'M001', 'Kepala Biro'),
('O002', 'B002', 'K002', 'M002', 'Kepala Departemen'),
('O003', 'B003', 'K003', 'M003', 'Kepala Departemen'),
('O004', 'B004', 'K004', 'M004', 'Kepala Departemen'),
('O005', 'B005', 'K005', 'M005', 'Kepala Departemen');

-- INSERT SURAT_PENGAJUAN
INSERT INTO SURAT_PENGAJUAN (No_Surat, ID_Ormawa, ID_Biro, ID_Kepengurusan, Perihal_Surat, Nama_Kegiatan, Estimasi_Peserta, Tgl_Pengajuan, Status_Akhir) VALUES
('SP001', 'O001', 'B001', 'K001', 'Permohonan peminjaman lokasi dan barang', 'Seminar Kepemimpinan', 150, '2023-03-01', 'Disetujui'),
('SP002', 'O002', 'B002', 'K002', 'Permohonan peminjaman lokasi dan barang', 'Workshop Komunikasi', 100, '2024-03-01', 'Disetujui'),
('SP003', 'O003', 'B003', 'K003', 'Permohonan peminjaman lokasi dan barang', 'Festival Seni', 300, '2025-03-01', 'Ditolak'),
('SP004', 'O004', 'B004', 'K004', 'Permohonan peminjaman lokasi dan barang', 'Bakti Sosial', 80, '2026-03-01', 'Diajukan'),
('SP005', 'O005', 'B005', 'K005', 'Permohonan peminjaman lokasi dan barang', 'Diskusi Kebangsaan', 60, '2026-11-15', 'Draf');

-- INSERT JEJAK_PERSETUJUAN_PIMPINAN
INSERT INTO JEJAK_PERSETUJUAN_PIMPINAN (ID_Jejak, No_Surat, ID_Pengguna, Tgl_Waktu_Klik, Status_Verifikasi, Catatan_Revisi, Tahap_Disposisi) VALUES
('J001', 'SP001', 'P005', '2023-03-02 09:00:00', 'Revisi', 'Lengkapi susunan acara.', 1),
('J002', 'SP001', 'P005', '2023-03-03 10:00:00', 'ACC', NULL, 1),
('J003', 'SP002', 'P005', '2024-03-02 09:00:00', 'Revisi', 'Perjelas kebutuhan barang.', 1),
('J006', 'SP002', 'P005', '2024-03-04 09:00:00', 'ACC', NULL, 1),
('J004', 'SP002', 'P004', '2024-03-04 10:00:00', 'ACC', NULL, 2),
('J005', 'SP003', 'P005', '2025-03-02 11:00:00', 'Ditolak', 'Pengajuan tidak memenuhi ketentuan kegiatan.', 1);

-- INSERT LOKASI
INSERT INTO LOKASI (Kode_Lokasi, Nama_Tempat, Kawasan, Kapasitas_Orang) VALUES
('L001', 'Aula Utama', 'Kampus Dramaga', 300),
('L002', 'Auditorium', 'Kampus Dramaga', 200),
('L003', 'Ruang Seminar', 'Kampus Dramaga', 150),
('L004', 'Ruang Diskusi', 'Kampus Dramaga', 100),
('L005', 'Lapangan Utama', 'Kampus Dramaga', 1000);

-- INSERT JADWAL_SESI
INSERT INTO JADWAL_SESI (No_Surat, ID_Sesi, Kode_Lokasi, Tgl_Pelaksanaan, Jam_Mulai, Jam_Selesai) VALUES
('SP001', 'S001', 'L001', '2023-03-10', '08:00:00', '10:00:00'),
('SP001', 'S002', 'L002', '2023-03-10', '10:00:00', '12:00:00'),
('SP001', 'S003', 'L003', '2023-03-10', '13:00:00', '15:00:00'),
('SP002', 'S001', 'L004', '2024-03-10', '08:00:00', '10:00:00'),
('SP002', 'S002', 'L005', '2024-03-10', '10:00:00', '12:00:00'),
('SP002', 'S003', 'L004', '2024-03-11', '08:00:00', '10:00:00'),
('SP002', 'S004', 'L004', '2024-03-12', '08:00:00', '10:00:00'),
('SP002', 'S005', 'L004', '2024-03-13', '08:00:00', '10:00:00'),
('SP003', 'S001', 'L005', '2025-03-10', '09:00:00', '12:00:00'),
('SP004', 'S001', 'L004', '2026-03-10', '09:00:00', '11:00:00'),
('SP005', 'S001', 'L003', '2026-11-22', '08:00:00', '10:00:00');

-- INSERT BARANG_FASILITAS
INSERT INTO BARANG_FASILITAS (Kode_Barang, Nama_Barang, Stok_Tersedia) VALUES
('BRG001', 'Proyektor', 10),
('BRG002', 'Kursi', 500),
('BRG003', 'Mikrofon', 20),
('BRG004', 'Meja', 50),
('BRG005', 'Speaker', 10);

-- INSERT KERANJANG_PINJAM_BARANG
INSERT INTO KERANJANG_PINJAM_BARANG (No_Surat, ID_Keranjang, Kode_Barang, Jumlah_Dipinjam) VALUES
('SP001', 'KP001', 'BRG001', 1),
('SP001', 'KP002', 'BRG002', 150),
('SP001', 'KP003', 'BRG003', 2),
('SP002', 'KP004', 'BRG004', 5),
('SP002', 'KP005', 'BRG005', 1);

COMMIT;

-- Cek Cek

SELECT 'AKUN_PENGGUNA' AS Tabel, COUNT(*) AS Jumlah FROM AKUN_PENGGUNA
UNION ALL
SELECT 'MAHASISWA', COUNT(*) FROM MAHASISWA
UNION ALL
SELECT 'PIMPINAN_KAMPUS', COUNT(*) FROM PIMPINAN_KAMPUS
UNION ALL
SELECT 'ORMAWA_EKSEKUTIF_PKU', COUNT(*) FROM ORMAWA_EKSEKUTIF_PKU
UNION ALL
SELECT 'BIRO_DEPARTEMEN', COUNT(*) FROM BIRO_DEPARTEMEN
UNION ALL
SELECT 'KEPENGURUSAN', COUNT(*) FROM KEPENGURUSAN
UNION ALL
SELECT 'SURAT_PENGAJUAN', COUNT(*) FROM SURAT_PENGAJUAN
UNION ALL
SELECT 'JEJAK_PERSETUJUAN_PIMPINAN', COUNT(*) FROM JEJAK_PERSETUJUAN_PIMPINAN
UNION ALL
SELECT 'LOKASI', COUNT(*) FROM LOKASI
UNION ALL
SELECT 'JADWAL_SESI', COUNT(*) FROM JADWAL_SESI
UNION ALL
SELECT 'BARANG_FASILITAS', COUNT(*) FROM BARANG_FASILITAS
UNION ALL
SELECT 'KERANJANG_PINJAM_BARANG', COUNT(*) FROM KERANJANG_PINJAM_BARANG;