-- ============================================================================
-- SUPABASE DATABASE SETUP FOR QURBAN APP
-- Copy and paste these SQL statements into the Supabase SQL Editor
-- Project URL: https://jihucyprhzbitrrnkivx.supabase.co
-- ============================================================================

-- ============================================================================
-- TABLE 1: families (Kepala Keluarga dan Data Keluarga)
-- ============================================================================
CREATE TABLE IF NOT EXISTS families (
  id TEXT PRIMARY KEY,
  head_name TEXT NOT NULL,
  phone TEXT NOT NULL UNIQUE,
  members TEXT[] DEFAULT '{}',  -- Array of member names
  savings_target NUMERIC(15,2) NOT NULL DEFAULT 0.00,
  target_type TEXT NOT NULL CHECK (target_type IN ('Kambing', '1/7 Sapi', 'Sapi Utuh')),
  rt TEXT NOT NULL DEFAULT 'RT 01',
  join_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for faster queries
CREATE INDEX idx_families_phone ON families(phone);
CREATE INDEX idx_families_rt ON families(rt);
CREATE INDEX idx_families_target_type ON families(target_type);

-- ============================================================================
-- TABLE 2: transactions (Riwayat Transaksi Setoran/Penarikan)
-- ============================================================================
CREATE TABLE IF NOT EXISTS transactions (
  id TEXT PRIMARY KEY,
  family_id TEXT NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  family_name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('Setoran', 'Penarikan')),
  amount NUMERIC(15,2) NOT NULL,
  date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status TEXT NOT NULL DEFAULT 'Approved' CHECK (status IN ('Pending', 'Approved', 'Rejected')),
  notes TEXT,
  receipt_image TEXT,  -- Base64 encoded or file path
  rt TEXT NOT NULL DEFAULT 'RT 01',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for faster queries
CREATE INDEX idx_transactions_family_id ON transactions(family_id);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_date ON transactions(date DESC);
CREATE INDEX idx_transactions_type ON transactions(type);
CREATE INDEX idx_transactions_rt ON transactions(rt);

-- ============================================================================
-- TABLE 3: announcements (Pengumuman dari Masjid)
-- ============================================================================
CREATE TABLE IF NOT EXISTS announcements (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  is_important BOOLEAN NOT NULL DEFAULT false,
  date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for faster queries
CREATE INDEX idx_announcements_date ON announcements(date DESC);
CREATE INDEX idx_announcements_is_important ON announcements(is_important);

-- ============================================================================
-- TABLE 4: users (Account Admin dan User)
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('admin', 'user')),
  phone TEXT,
  email TEXT,
  full_name TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  last_login TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for faster queries
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_phone ON users(phone);

-- ============================================================================
-- VIEW: family_balance_summary (Ringkasan Saldo Keluarga)
-- ============================================================================
CREATE VIEW family_balance_summary AS
SELECT 
  f.id,
  f.head_name,
  f.phone,
  f.rt,
  f.target_type,
  f.savings_target,
  COALESCE(SUM(
    CASE 
      WHEN t.type = 'Setoran' AND t.status = 'Approved' THEN t.amount
      WHEN t.type = 'Penarikan' AND t.status = 'Approved' THEN -t.amount
      ELSE 0
    END
  ), 0) AS current_balance,
  COUNT(CASE WHEN t.status = 'Pending' THEN 1 END) AS pending_transactions,
  (COALESCE(SUM(
    CASE 
      WHEN t.type = 'Setoran' AND t.status = 'Approved' THEN t.amount
      WHEN t.type = 'Penarikan' AND t.status = 'Approved' THEN -t.amount
      ELSE 0
    END
  ), 0) / f.savings_target * 100)::NUMERIC(5,2) AS progress_percentage
FROM families f
LEFT JOIN transactions t ON f.id = t.family_id
GROUP BY f.id, f.head_name, f.phone, f.rt, f.target_type, f.savings_target;

-- ============================================================================
-- VIEW: transaction_summary (Ringkasan Transaksi berdasarkan Status)
-- ============================================================================
CREATE VIEW transaction_summary AS
SELECT 
  status,
  COUNT(*) AS total_transactions,
  SUM(amount) AS total_amount,
  AVG(amount) AS avg_amount
FROM transactions
GROUP BY status;

-- ============================================================================
-- STORED PROCEDURE: update_family_timestamp()
-- ============================================================================
CREATE OR REPLACE FUNCTION update_family_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_family_timestamp
BEFORE UPDATE ON families
FOR EACH ROW
EXECUTE FUNCTION update_family_timestamp();

-- ============================================================================
-- STORED PROCEDURE: update_transaction_timestamp()
-- ============================================================================
CREATE OR REPLACE FUNCTION update_transaction_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_transaction_timestamp
BEFORE UPDATE ON transactions
FOR EACH ROW
EXECUTE FUNCTION update_transaction_timestamp();

-- ============================================================================
-- STORED PROCEDURE: update_announcement_timestamp()
-- ============================================================================
CREATE OR REPLACE FUNCTION update_announcement_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_announcement_timestamp
BEFORE UPDATE ON announcements
FOR EACH ROW
EXECUTE FUNCTION update_announcement_timestamp();

-- ============================================================================
-- SAMPLE DATA (Optional - uncomment to insert demo data)
-- ============================================================================

-- Insert sample families
INSERT INTO families (id, head_name, phone, members, savings_target, target_type, rt, join_date) VALUES
('FAM_1', 'H. Slamet Rahardjo', '08123456789', '{"Hj. Aminah (Istri)", "Ahmad (Anak)", "Fatimah (Anak)"}', 24500000, 'Sapi Utuh', 'RT 01', NOW() - INTERVAL '120 days'),
('FAM_2', 'Pak Budi Santoso', '08234567890', '{"Siti (Istri)", "Roni (Anak)"}', 3500000, '1/7 Sapi', 'RT 02', NOW() - INTERVAL '90 days'),
('FAM_3', 'Ustadz Ahmad Rifai', '08345678901', '{"Sarah (Istri)", "Zainab (Anak)", "Ali (Anak)"}', 3500000, 'Kambing', 'RT 03', NOW() - INTERVAL '80 days'),
('FAM_4', 'Ibu Siti Aminah', '08456789012', '{"Hasan (Anak)", "Husain (Anak)"}', 3500000, '1/7 Sapi', 'RT 04', NOW() - INTERVAL '60 days'),
('FAM_5', 'Pak Yusuf Habibie', '08567890123', '{"Habibah (Istri)"}', 3500000, 'Kambing', 'RT 05', NOW() - INTERVAL '30 days');

-- Insert sample transactions
INSERT INTO transactions (id, family_id, family_name, type, amount, date, status, notes, rt) VALUES
('TX_1', 'FAM_1', 'H. Slamet Rahardjo', 'Setoran', 8000000, NOW() - INTERVAL '100 days', 'Approved', 'Setoran Awal Qurban Sapi Utuh', 'RT 01'),
('TX_2', 'FAM_1', 'H. Slamet Rahardjo', 'Setoran', 5000000, NOW() - INTERVAL '60 days', 'Approved', 'Tabungan Qurban Tahap 2', 'RT 01'),
('TX_3', 'FAM_1', 'H. Slamet Rahardjo', 'Setoran', 5000000, NOW() - INTERVAL '30 days', 'Approved', 'Tabungan Qurban Tahap 3', 'RT 01'),
('TX_4', 'FAM_2', 'Pak Budi Santoso', 'Setoran', 1500000, NOW() - INTERVAL '80 days', 'Approved', 'Setoran pertama 1/7 Sapi', 'RT 02'),
('TX_5', 'FAM_2', 'Pak Budi Santoso', 'Setoran', 1000000, NOW() - INTERVAL '40 days', 'Approved', 'Tabungan bulanan Mei', 'RT 02'),
('TX_6', 'FAM_3', 'Ustadz Ahmad Rifai', 'Setoran', 2000000, NOW() - INTERVAL '70 days', 'Approved', 'Setoran awal tabungan kambing', 'RT 03'),
('TX_7', 'FAM_3', 'Ustadz Ahmad Rifai', 'Setoran', 1500000, NOW() - INTERVAL '15 days', 'Approved', 'Pelunasan Qurban Kambing', 'RT 03'),
('TX_8', 'FAM_4', 'Ibu Siti Aminah', 'Setoran', 1200000, NOW() - INTERVAL '50 days', 'Approved', 'Setoran 1/7 sapi Al-Falah', 'RT 04'),
('TX_9', 'FAM_5', 'Pak Yusuf Habibie', 'Setoran', 500000, NOW() - INTERVAL '20 days', 'Approved', 'Tabungan Kambing Perdana', 'RT 05'),
('TX_PENDING_1', 'FAM_2', 'Pak Budi Santoso', 'Setoran', 1000000, NOW() - INTERVAL '4 hours', 'Pending', 'Transfer Bank Mandiri - Mohon Verifikasi', 'RT 02'),
('TX_PENDING_2', 'FAM_4', 'Ibu Siti Aminah', 'Setoran', 800000, NOW() - INTERVAL '1 day', 'Pending', 'Titip Tunai Melalui Relawan Masjid', 'RT 04'),
('TX_WITHDRAW_1', 'FAM_5', 'Pak Yusuf Habibie', 'Penarikan', 100000, NOW() - INTERVAL '5 days', 'Approved', 'Koreksi penarikan administratif', 'RT 05');

-- Insert sample announcements
INSERT INTO announcements (id, title, content, is_important, date) VALUES
('ANN_1', 'Batas Akhir (Cut-off) Tabungan Qurban', 'Diberitahukan kepada seluruh jamaah bahwa batas akhir penyetoran tabungan qurban periode 1447 H adalah 10 hari sebelum Idul Adha. Harap melakukan pelunasan sebelum tanggal tersebut agar pembelian hewan qurban dapat dikoordinasikan secara optimal oleh panitia.', true, NOW() - INTERVAL '2 days'),
('ANN_2', 'Update Harga Standar Hewan Qurban 1447 H', 'Berdasarkan rapat panitia qurban masjid Al-Falah, harga standar hewan qurban tahun ini adalah: - 1 Ekor Kambing: Rp 3.500.000 - 1/7 Sapi (Iuran Kelompok): Rp 3.500.000 - 1 Ekor Sapi Utuh: Rp 24.500.000. Bagi jamaah yang tabungannya telah mencapai target, panitia akan segera mengonfirmasi status keikutsertaan.', false, NOW() - INTERVAL '5 days'),
('ANN_3', 'Layanan Jemput Setoran Qurban Manual', 'Bagi sesepuh atau jamaah yang mengalami kendala melakukan penyetoran ke masjid atau transfer, panitia masjid menyediakan layanan jemput setoran ke rumah. Hubungi Admin Masjid Al-Falah via WA untuk menjadwalkan petugas relawan.', false, NOW() - INTERVAL '10 days');

-- Insert sample users (Admin dan Jamaah)
INSERT INTO users (id, username, password, role, phone, email, full_name, is_active) VALUES
-- Admin User
('USER_ADMIN_1', 'admin', 'admin123', 'admin', '081234567890', 'admin@masjid.com', 'Admin Masjid Al-Falah', true),
-- Regular Users (linked to families by phone number)
('USER_1', 'slamet', 'password123', 'user', '08123456789', 'slamet@email.com', 'H. Slamet Rahardjo', true),
('USER_2', 'budi', 'password123', 'user', '08234567890', 'budi@email.com', 'Pak Budi Santoso', true),
('USER_3', 'ahmad', 'password123', 'user', '08345678901', 'ahmad@email.com', 'Ustadz Ahmad Rifai', true),
('USER_4', 'siti', 'password123', 'user', '08456789012', 'siti@email.com', 'Ibu Siti Aminah', true),
('USER_5', 'yusuf', 'password123', 'user', '08567890123', 'yusuf@email.com', 'Pak Yusuf Habibie', true);

-- ============================================================================
-- GRANT PERMISSIONS (Jika menggunakan RLS)
-- ============================================================================
-- ALTER TABLE families ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;

-- CREATE POLICY "Allow public read" ON families FOR SELECT USING (true);
-- CREATE POLICY "Allow public read" ON transactions FOR SELECT USING (true);
-- CREATE POLICY "Allow public read" ON announcements FOR SELECT USING (true);

-- ============================================================================
-- END OF SETUP SCRIPT
-- ============================================================================
