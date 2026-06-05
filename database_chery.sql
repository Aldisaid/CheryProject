-- ============================================================
-- PANDUAN DATABASE - PT. CHERRY LAMDA SEJAHTERA
-- Jalankan query ini di phpMyAdmin (Database: chery_lamda_db)
-- ============================================================

CREATE DATABASE IF NOT EXISTS chery_lamda_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE chery_lamda_db;

-- ============================================================
-- TABEL 1: users
-- Untuk autentikasi login sistem
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  username    VARCHAR(50)  NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL COMMENT 'Simpan sebagai hash bcrypt/md5',
  nama_lengkap VARCHAR(100) NOT NULL,
  role        ENUM('admin','sales','spv') NOT NULL DEFAULT 'sales',
  is_active   TINYINT(1) NOT NULL DEFAULT 1,
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Data awal / demo
INSERT INTO users (username, password, nama_lengkap, role) VALUES
  ('admin',  MD5('admin'),  'Admin Sales',   'admin'),
  ('sales1', MD5('sales1'), 'Ryan Malik',    'sales'),
  ('sales2', MD5('sales2'), 'Dino Harry',    'sales'),
  ('spv1',   MD5('spv1'),   'Taufik Zuliman','spv');


-- ============================================================
-- TABEL 2: customers
-- Data profil pembeli / customer
-- ============================================================
CREATE TABLE IF NOT EXISTS customers (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  nama_customer   VARCHAR(150) NOT NULL,
  jenis_kelamin   ENUM('Male','Female','Perusahaan') NOT NULL,
  nomor_ktp       VARCHAR(20)  UNIQUE COMMENT 'NIK KTP / ID Perusahaan',
  nomor_telepon   VARCHAR(20),
  alamat_jalan    VARCHAR(255),
  kelurahan_kecamatan VARCHAR(100),
  kota_kabupaten  VARCHAR(100),
  kode_pos        VARCHAR(10),
  provinsi        VARCHAR(100),
  kota            VARCHAR(100),
  created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Data contoh
INSERT INTO customers (nama_customer, jenis_kelamin, nomor_ktp, nomor_telepon, alamat_jalan, kota_kabupaten, provinsi, kota) VALUES
  ('Naila Ramadhani',   'Female',     '31741170014253', '82123862395', 'Jl. Kesehatan III RT.003 RW.004', 'Jakarta Selatan', 'DKI Jakarta', 'Jakarta Selatan'),
  ('Calvin Akbar',      'Male',       '3174010101900001', '081234567890', 'Jl. Sudirman No.1', 'Jakarta Selatan', 'DKI Jakarta', 'Jakarta Selatan'),
  ('Aldi Rivaldo Said', 'Male',       '3674010202900001', '081234567891', 'Jl. Pahlawan No.5', 'Tangerang Selatan', 'Banten', 'Tangerang Selatan'),
  ('Yusnita Ayu Habibah', 'Female',   '3674010303900001', '081234567892', 'Jl. Melati No.10', 'Tangerang Selatan', 'Banten', 'Tangerang Selatan');


-- ============================================================
-- TABEL 3: kendaraan (Unit / Vehicle)
-- Data spesifikasi kendaraan yang dibeli
-- ============================================================
CREATE TABLE IF NOT EXISTS kendaraan (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  vin             VARCHAR(30) NOT NULL UNIQUE COMMENT 'Vehicle Identification Number / Nomor Rangka',
  material_name   VARCHAR(150) NOT NULL COMMENT 'Nama tipe kendaraan',
  warna           VARCHAR(50),
  tahun_produksi  YEAR,
  created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO kendaraan (vin, material_name, warna, tahun_produksi) VALUES
  ('MF7KB27B8TJ000631', 'Tiggo 9 CSH AWD Pine Black', 'PINE BLACK', 2026),
  ('B12371823HH451245127', 'TIGGO 8 CSH', 'WHITE', 2025),
  ('H123HY88F6DS8F7Q988', 'TIGGO CROSS CSH', 'SILVER', 2025),
  ('U31UG23G12H3GYLK12', 'ICAR PREMIUM', 'BLACK', 2025);


-- ============================================================
-- TABEL 4: spk (Surat Pemesanan Kendaraan)
-- Data transaksi pemesanan kendaraan
-- ============================================================
CREATE TABLE IF NOT EXISTS spk (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  no_spk        VARCHAR(20) NOT NULL UNIQUE,
  customer_id   INT NOT NULL,
  kendaraan_id  INT NOT NULL,
  nama_sales    VARCHAR(100),
  nama_spv      VARCHAR(100),
  sumber        ENUM('WALK IN','WEBSITE','REFERRAL','TRANSMART CIBUBUR','EVENT','SOCIAL MEDIA','LAINNYA') NOT NULL,
  tanggal_spk   DATE NOT NULL,
  status        ENUM('AKTIF','SELESAI','BATAL') NOT NULL DEFAULT 'AKTIF',
  keterangan    TEXT,
  created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id)  REFERENCES customers(id)  ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (kendaraan_id) REFERENCES kendaraan(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO spk (no_spk, customer_id, kendaraan_id, nama_sales, nama_spv, sumber, tanggal_spk) VALUES
  ('CBR0001', 2, 2, 'RYAN MALIK',  'TAUFIK ZULIMAN', 'WALK IN',          '2026-03-18'),
  ('CBR0002', 3, 3, 'DINO HARRY',  'RAIFAN RADANA',  'TRANSMART CIBUBUR','2026-02-29'),
  ('CBR0003', 4, 4, 'ARIF HAMAN',  'PANDU RINATA',   'WEBSITE',          '2026-01-01');


-- ============================================================
-- TABEL 5: report_stnk
-- Data pengurusan STNK kendaraan
-- ============================================================
CREATE TABLE IF NOT EXISTS report_stnk (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  kode_data     VARCHAR(20) NOT NULL UNIQUE,
  spk_id        INT,
  customer_id   INT NOT NULL,
  kendaraan_id  INT NOT NULL,
  nomor_plat    VARCHAR(15),
  nama_sales    VARCHAR(100),
  nama_spv      VARCHAR(100),
  ket_accounts_receivable TEXT COMMENT 'Keterangan piutang / pembayaran',
  tanggal_jadi  DATE,
  status_stnk   ENUM('PROSES','SELESAI','KENDALA') NOT NULL DEFAULT 'PROSES',
  created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id)  REFERENCES customers(id)  ON DELETE RESTRICT,
  FOREIGN KEY (kendaraan_id) REFERENCES kendaraan(id) ON DELETE RESTRICT,
  FOREIGN KEY (spk_id)       REFERENCES spk(id) ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO report_stnk (kode_data, spk_id, customer_id, kendaraan_id, nomor_plat, nama_sales, nama_spv, tanggal_jadi, status_stnk) VALUES
  ('121908', 1, 2, 2, 'B1234ABC', 'RYAN MALIK',  'TAUFIK ZULIMAN', '2025-12-25', 'SELESAI'),
  ('128467', 2, 3, 3, 'B1234CBA', 'DINO HARRY',  'RAIFAN RADANA',  '2026-01-21', 'SELESAI'),
  ('123645', 3, 4, 4, 'B1234SSL', 'ARIF HAMAN',  'PANDU RINATA',   '2026-02-15', 'SELESAI');


-- ============================================================
-- TABEL 6: report_bpkb
-- Data pengurusan BPKB kendaraan
-- ============================================================
CREATE TABLE IF NOT EXISTS report_bpkb (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  kode_data     VARCHAR(20) NOT NULL UNIQUE,
  spk_id        INT,
  customer_id   INT NOT NULL,
  kendaraan_id  INT NOT NULL,
  nomor_bpkb    VARCHAR(30) COMMENT 'Nomor sertifikat BPKB',
  nama_sales    VARCHAR(100),
  nama_spv      VARCHAR(100),
  ket_accounts_receivable TEXT COMMENT 'Keterangan piutang / pembayaran',
  tanggal_jadi  DATE,
  status_bpkb   ENUM('PROSES','SELESAI','KENDALA') NOT NULL DEFAULT 'PROSES',
  created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id)  REFERENCES customers(id)  ON DELETE RESTRICT,
  FOREIGN KEY (kendaraan_id) REFERENCES kendaraan(id) ON DELETE RESTRICT,
  FOREIGN KEY (spk_id)       REFERENCES spk(id) ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO report_bpkb (kode_data, spk_id, customer_id, kendaraan_id, nomor_bpkb, nama_sales, nama_spv, tanggal_jadi, status_bpkb) VALUES
  ('121908', 1, 2, 2, 'AA-00000111', 'RYAN MALIK', 'TAUFIK ZULIMAN', '2025-12-25', 'SELESAI'),
  ('128467', 2, 3, 3, 'AA-00000112', 'DINO HARRY', 'RAIFAN RADANA',  '2026-01-21', 'SELESAI'),
  ('123645', 3, 4, 4, 'AA-00000113', 'ARIF HAMAN', 'PANDU RINATA',   '2026-02-15', 'SELESAI');


-- ============================================================
-- INDEX TAMBAHAN (untuk mempercepat pencarian)
-- ============================================================
CREATE INDEX idx_stnk_nama   ON report_stnk (kode_data);
CREATE INDEX idx_bpkb_nama   ON report_bpkb (kode_data);
CREATE INDEX idx_spk_no      ON spk (no_spk);
CREATE INDEX idx_cust_nama   ON customers (nama_customer);
CREATE INDEX idx_kend_vin    ON kendaraan (vin);

-- ============================================================
-- RINGKASAN TABEL YANG HARUS DIBUAT DI phpMyAdmin:
--
-- 1. users          → Login akun pengguna sistem
-- 2. customers      → Data profil customer / pembeli
-- 3. kendaraan      → Data spesifikasi unit kendaraan (VIN, tipe, warna)
-- 4. spk            → Surat Pemesanan Kendaraan (transaksi)
-- 5. report_stnk    → Laporan proses pengurusan STNK
-- 6. report_bpkb    → Laporan proses pengurusan BPKB
-- ============================================================
