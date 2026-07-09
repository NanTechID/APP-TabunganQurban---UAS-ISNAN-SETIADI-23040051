# 🔧 Troubleshooting Login Error

## Error Message
```
Kesalahan: Assertion failed: 
"You must initialize the supabase instance before calling Supabase.instance"
```

---

## 🔍 Penyebab Error

Error ini terjadi karena **Supabase belum diinisialisasi dengan benar** atau **tabel `users` belum dibuat** di Supabase.

---

## ✅ Solusi (Langkah-Langkah)

### Step 1️⃣: Cek Koneksi Internet
- ✅ Pastikan perangkat terhubung ke internet
- ✅ Buka https://jihucyprhzbitrrnkivx.supabase.co di browser untuk verifikasi

### Step 2️⃣: Execute SQL Script di Supabase ⚠️ PENTING!
**Ini adalah step yang paling penting!**

```
1. Buka: https://app.supabase.com
2. Login dengan akun Supabase Anda
3. Pilih project: jihucyprhzbitrrnkivx
4. Di sidebar kiri, klik: SQL Editor
5. Klik: New Query
6. Copy-paste SELURUH isi file: SUPABASE_SETUP.sql
7. Klik tombol: Run / Execute ▶️
8. Tunggu hingga muncul pesan: "Success ✓"
```

**⚠️ CRITICAL:** Jika belum execute SQL, tabel `users` tidak ada dan login akan gagal!

### Step 3️⃣: Verifikasi Tabel Dibuat
Setelah SQL dijalankan, verifikasi di Supabase:
```
1. Klik: Table Editor (di sidebar kiri)
2. Cek daftar tabel, harus ada:
   ✓ families
   ✓ transactions
   ✓ announcements
   ✓ users  ← PENTING! Harus ada tabel ini
```

### Step 4️⃣: Cek Sample Data Users
Di Supabase Table Editor:
```
1. Klik tabel: users
2. Verifikasi ada data:
   - 1 admin user: username=admin, password=admin123
   - 5 regular users: slamet, budi, ahmad, siti, yusuf
```

### Step 5️⃣: Restart App
```bash
1. Close app completely
2. Run: flutter clean
3. Run: flutter pub get
4. Run: flutter run
```

---

## 🎯 Testing Login

Setelah SQL dijalankan dan app di-restart:

### Admin Login
- Tab: **Admin Masjid**
- Username: `admin`
- Password: `admin123`
- Click: **MASUK SECARA AMAN**

### User Login
- Tab: **Jamaah**
- Phone/Username: `08123456789` atau `slamet`
- Click: **MASUK KE TABUNGAN**

---

## 🐛 Jika Masih Error

### Error 1: "PostgreSQL error"
```
❌ Kemungkinan: SQL script belum dijalankan dengan benar
✅ Solusi:
   - Pastikan tidak ada error saat menjalankan SQL
   - Cek di SQL Editor → Recent queries → lihat error message
   - Jalankan SQL lagi, perhatikan error
```

### Error 2: "Supabase tidak terhubung"
```
❌ Kemungkinan: Koneksi internet putus atau database offline
✅ Solusi:
   - Cek koneksi internet
   - Cek status Supabase di https://status.supabase.com
   - Pastikan project aktif (tidak di-pause)
   - Restart router/WiFi
```

### Error 3: "Username atau password salah"
```
❌ Kemungkinan: Credentials salah atau case-sensitive
✅ Solusi:
   - Admin: username=admin (lowercase), password=admin123
   - User: phone=08123456789 (dengan 08), password=password123
   - Passwords adalah case-sensitive!
```

### Error 4: "Tabel users tidak ditemukan"
```
❌ Kemungkinan: SQL script belum selesai dijalankan
✅ Solusi:
   - Buka SQL Editor
   - Cek di "Recents" apakah ada error
   - Jalankan SQL script dari awal
   - Cek hasilnya di Table Editor
```

---

## 📋 Checklist Pre-Login

Sebelum login, pastikan semua ini ✅:

- [ ] Koneksi internet aktif
- [ ] SQL script telah dijalankan di Supabase
- [ ] Tabel `users` ada di Table Editor
- [ ] Ada minimal 1 admin dan 1 user di tabel users
- [ ] App sudah di-clean dan pub-get
- [ ] App sudah di-restart

---

## 🔐 Verify Credentials di Supabase

Untuk memastikan data users benar:

1. Buka: https://app.supabase.com
2. Buka project: jihucyprhzbitrrnkivx
3. Klik: Table Editor → users
4. Lihat data, seharusnya ada:

```
username  | password    | role | full_name             | phone
----------|-------------|------|-----------------------|----------
admin     | admin123    | admin| Admin Masjid Al-Falah | 081234567890
slamet    | password123 | user | H. Slamet Rahardjo    | 08123456789
budi      | password123 | user | Pak Budi Santoso      | 08234567890
ahmad     | password123 | user | Ustadz Ahmad Rifai    | 08345678901
siti      | password123 | user | Ibu Siti Aminah       | 08456789012
yusuf     | password123 | user | Pak Yusuf Habibie     | 08567890123
```

---

## 🆘 Masih Stuck? Check This

### 1️⃣ View Supabase Logs
```
1. Buka: https://app.supabase.com
2. Pilih project
3. Klik: Database → Query performance
4. Cari error logs
```

### 2️⃣ Check SQLite Debug
Buka Debug Console di VS Code:
```
Ctrl+Shift+` (backtick) untuk membuka terminal
Lihat output dari: "✅ Supabase initialized successfully" 
atau "❌ Supabase initialization error: ..."
```

### 3️⃣ Test Connection Manual
```dart
// Buka lib/main.dart, di main() tambah:
print('Testing Supabase connection...');
final result = await Supabase.instance.client.from('users').select().limit(1);
print('Connection test result: $result');
```

---

## 📞 Summary

**Masalah:** Supabase instance tidak terinialisasi  
**Penyebab Utama:** Tabel users belum dibuat (SQL belum dijalankan)  
**Solusi Cepat:** Execute SUPABASE_SETUP.sql di Supabase SQL Editor  
**Kredensial Default:**
- Admin: admin / admin123
- User: 08123456789 (slamet) / password123

---

## ✨ Setelah Login Berhasil

Jika login berhasil, Anda akan melihat:
- ✅ Dashboard Admin (jika login sebagai admin)
- ✅ Dashboard User dengan data keluarga (jika login sebagai user)
- ✅ Welcome message dengan nama pengguna

Selamat! 🎉 Supabase authentication sudah bekerja!
