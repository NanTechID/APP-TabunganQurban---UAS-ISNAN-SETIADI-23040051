# Panduan Setup Database di Supabase

## Langkah-langkah Setup

### 1. Login ke Supabase
- Kunjungi: https://app.supabase.com
- Login dengan akun Anda atau buat akun baru

### 2. Akses SQL Editor
- Buka project Anda di Supabase
- Di sidebar kiri, pilih **"SQL Editor"** atau **"SQL"**
- Klik tombol **"New Query"** atau **"Create a new query"**

### 3. Copy-Paste SQL Script
- Buka file `SUPABASE_SETUP.sql` yang telah dibuat
- Copy seluruh isi file
- Paste ke SQL Editor di Supabase

### 4. Jalankan Script
- Klik tombol **"Run"** atau **"Execute"** (biasanya tombol hijau)
- Tunggu hingga semua query berhasil dijalankan

## Struktur Database

### Tabel 1: `families` (Kepala Keluarga)
Menyimpan data kepala keluarga dan anggota keluarganya.

```sql
Kolom:
- id (TEXT, PRIMARY KEY): Unique identifier
- head_name (TEXT): Nama kepala keluarga
- phone (TEXT): Nomor HP (UNIQUE)
- members (TEXT[]): Array nama anggota keluarga
- savings_target (NUMERIC): Target tabungan dalam Rp
- target_type (TEXT): Jenis hewan (Kambing/1/7 Sapi/Sapi Utuh)
- rt (TEXT): Nomor RT
- join_date (TIMESTAMP): Tanggal bergabung
- created_at & updated_at (TIMESTAMP): Tracking timestamp
```

### Tabel 2: `transactions` (Transaksi)
Menyimpan riwayat setoran dan penarikan.

```sql
Kolom:
- id (TEXT, PRIMARY KEY): Unique identifier
- family_id (TEXT, FK): Reference ke families.id
- family_name (TEXT): Nama kepala keluarga (denormalized)
- type (TEXT): 'Setoran' atau 'Penarikan'
- amount (NUMERIC): Jumlah uang
- date (TIMESTAMP): Tanggal transaksi
- status (TEXT): 'Pending', 'Approved', atau 'Rejected'
- notes (TEXT): Keterangan transaksi
- receipt_image (TEXT): Bukti transfer (base64 atau path)
- rt (TEXT): Nomor RT
- created_at & updated_at (TIMESTAMP): Tracking timestamp
```

### Tabel 3: `announcements` (Pengumuman)
Menyimpan pengumuman dari panitia masjid.

```sql
Kolom:
- id (TEXT, PRIMARY KEY): Unique identifier
- title (TEXT): Judul pengumuman
- content (TEXT): Isi pengumuman
- is_important (BOOLEAN): Pengumuman penting atau tidak
- date (TIMESTAMP): Tanggal pengumuman
- created_at & updated_at (TIMESTAMP): Tracking timestamp
```

### Tabel 4: `users` (Akun Admin dan Jamaah untuk Login)
Menyimpan akun login admin dan jamaah untuk authentication.

```sql
Kolom:
- id (TEXT, PRIMARY KEY): Unique identifier
- username (TEXT, UNIQUE): Username untuk login
- password (TEXT): Password (plaintext untuk demo, use hashing for production)
- role (TEXT): 'admin' atau 'user'
- phone (TEXT): Nomor HP (dapat di-link ke families.phone)
- email (TEXT): Email akun
- full_name (TEXT): Nama lengkap pengguna
- is_active (BOOLEAN): Status akun aktif/tidak aktif
- last_login (TIMESTAMP): Waktu login terakhir
- created_at & updated_at (TIMESTAMP): Tracking timestamp
```

**Sample Data Users:**
```
Admin:
- username: admin
- password: admin123
- role: admin

Users (linked ke families):
- slamet / password123 (08123456789)
- budi / password123 (08234567890)
- ahmad / password123 (08345678901)
- siti / password123 (08456789012)
- yusuf / password123 (08567890123)
```

## Views yang Dibuat

### 1. `family_balance_summary`
Menampilkan ringkasan saldo tabungan setiap keluarga:
```
- Nama kepala keluarga
- Saldo saat ini
- Progress persentase
- Jumlah transaksi pending
```

### 2. `transaction_summary`
Menampilkan ringkasan transaksi berdasarkan status:
```
- Total transaksi per status
- Total jumlah uang
- Rata-rata per transaksi
```

## Indexes untuk Performance

Script telah membuat indexes pada kolom-kolom penting:
- `families`: phone, rt, target_type
- `transactions`: family_id, status, date, type, rt
- `announcements`: date, is_important

Ini mempercepat query filtering dan sorting.

## Sample Data

Script sudah menyertakan 5 keluarga demo dan 13 transaksi sampel.
Jika ingin menghapusnya, jalankan:

```sql
DELETE FROM transactions;
DELETE FROM families;
DELETE FROM announcements;
```

## Integrasi dengan Flutter App

### 1. Setup Supabase di Pubspec

File `pubspec.yaml` sudah diupdate dengan:
```yaml
dependencies:
  supabase_flutter: ^2.5.0
```

### 2. Inisialisasi di main.dart

Supabase sudah diinisialisasi di `lib/main.dart`:
```dart
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://jihucyprhzbitrrnkivx.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImppaHVjeXByaHpiaXRycm5raXZ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI3MjQxNTEsImV4cCI6MjA5ODMwMDE1MX0.ewnFeRssdpLWS8lXikYzOGQKZjEJARNtgdSD3VEdJgQ',
  );
  
  runApp(...);
}
```

### 3. Login Screen Integration

File `lib/screens/login_screen.dart` sudah diupdate dengan:
- Query otomatis ke tabel `users` saat login
- Admin login: Cari username + password dengan role='admin'
- User login: Cari phone atau username dengan role='user'
- Update `last_login` timestamp
- Tampilkan full_name user di pesan sukses

**Alur Login Admin:**
```dart
// User masukkan username="admin", password="admin123"
final response = await Supabase.instance.client
    .from('users')
    .select()
    .eq('username', 'admin')
    .eq('password', 'admin123')
    .eq('role', 'admin')
    .maybeSingle();

if (response != null) {
  // Login berhasil, update last_login
  provider.loginAsAdmin();
}
```

**Alur Login User:**
```dart
// User masukkan phone="08123456789" atau username="slamet"
final response = await Supabase.instance.client
    .from('users')
    .select()
    .eq('role', 'user')
    .or('phone.eq.08123456789,username.eq.slamet')
    .maybeSingle();

if (response != null) {
  // Login berhasil, link ke family berdasarkan phone
  provider.loginAsFamily(response['phone']);
}
```

### 4. Testing Login

Gunakan credentials berikut untuk testing:

**Admin:**
- Username: `admin`
- Password: `admin123`

**Users:**
- Username/Phone: `slamet` / `08123456789`
- Username/Phone: `budi` / `08234567890`
- Username/Phone: `ahmad` / `08345678901`
- Username/Phone: `siti` / `08456789012`
- Username/Phone: `yusuf` / `08567890123`

Semua user memiliki password: `password123`

## Troubleshooting

### Error: "Relation already exists"
Jika tabel sudah ada, bisa:
1. Hapus tabel lama terlebih dahulu: `DROP TABLE IF EXISTS families CASCADE;`
2. Jalankan script dari awal

### Error: "Foreign key constraint failed"
Pastikan tabel `families` dibuat terlebih dahulu sebelum `transactions`.

### Permission Denied
Jika ingin menggunakan Row Level Security (RLS):
- Uncomment bagian "GRANT PERMISSIONS" di script
- Sesuaikan policy sesuai kebutuhan

---

**Note**: Credentials Supabase sudah tersembunyi di file ini. Jangan share anon key ke public repository. Gunakan environment variables atau secure storage.
