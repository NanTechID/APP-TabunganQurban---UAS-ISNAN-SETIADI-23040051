# 🐄 Tabungan Qurban

> Aplikasi Flutter modern untuk membantu pengguna merencanakan, mencatat, dan memantau tabungan qurban secara mudah, aman, dan real-time menggunakan **Flutter** & **Supabase**.

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase&logoColor=white"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white"/>
  <img src="https://img.shields.io/badge/License-MIT-green"/>
</p>

---

## 📖 Tentang Aplikasi

**Tabungan Qurban** merupakan aplikasi mobile yang membantu pengguna mengelola tabungan qurban secara digital.

Dengan aplikasi ini, pengguna dapat:

- 💰 Menabung secara bertahap hingga target tercapai.
- 📊 Melihat perkembangan tabungan secara real-time.
- 📅 Mencatat setiap transaksi tabungan.
- 🎯 Menentukan target nominal qurban.
- 🔔 Mendapatkan pengingat untuk menabung.
- ☁️ Menyimpan data secara aman menggunakan Supabase.

---

# ✨ Fitur Utama

## 👤 Autentikasi
- 🔐 Login
- 📝 Registrasi
- 🔑 Reset Password
- 🚪 Logout

---

## 💵 Manajemen Tabungan

- ➕ Tambah tabungan
- ✏️ Edit tabungan
- 🗑️ Hapus tabungan
- 📋 Riwayat transaksi
- 💸 Catat setoran
- 🎯 Target tabungan
- 📈 Progress tabungan

---

## 📊 Dashboard

Dashboard menampilkan informasi seperti:

- 💰 Total Tabungan
- 🎯 Target Qurban
- 📈 Persentase Progress
- 📅 Riwayat Terbaru
- 🔥 Motivasi Menabung

---

## 🔔 Reminder

- ⏰ Pengingat menabung
- 📆 Jadwal tabungan mingguan
- 📢 Notifikasi target hampir tercapai

---

## 📈 Statistik

- 📊 Grafik perkembangan tabungan
- 💹 Total pemasukan
- 📅 Riwayat bulanan
- 🏆 Persentase pencapaian

---

# 🖼️ Screenshots


## 📸 Screenshots

<table align="center">
  <tr>
    <th>🔐 Login</th>
    <th>🛠️ Dashboard Admin</th>
  </tr>
  <tr>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/dfb0b625-9c42-4174-a173-205f5c060b17" width="250"/>
    </td>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/42675707-0629-4bac-9626-31296aa49ca5" width="250"/>
    </td>
  </tr>

  <tr>
    <th>👤 Dashboard User</th>
    <th>💰 Tambah Tabungan</th>
  </tr>
  <tr>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/7096c759-ca84-49fe-b20c-08c602f195ee" width="250"/>
    </td>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/1a62674b-6900-4cdb-9503-d42c08394e79" width="250"/>
    </td>
  </tr>

  <tr>
    <th colspan="2">📋 Riwayat Tabungan</th>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <img src="https://github.com/user-attachments/assets/3e9c850c-aacb-43a9-8e1d-d9d73960481b" width="250"/>
    </td>
  </tr>
</table>


---

---
# 🗄️ Database Supabase

<table>
  <tr>
    <td align="center" width="50%">
      <b>Announcement Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/1acadd62-e4cf-4435-8d4b-926d43a366d8" width="100%">
    </td>
    <td align="center" width="50%">
      <b>Families Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/44c82f19-7360-43ed-92e6-3d354671175f" width="100%">
    </td>
  </tr>

  <tr>
    <td align="center">
      <b>Family Balance Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/c2c72b34-fa24-4e59-867b-d20cd1013e23" width="100%">
    </td>
    <td align="center">
      <b>Transaction Summary Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/e8778290-a885-42d4-a802-9e931ea1dbbd" width="100%">
    </td>
  </tr>

  <tr>
    <td align="center">
      <b>Transactions Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/5046300e-0a4b-4040-8f57-2b9a8bedbec7" width="100%">
    </td>
    <td align="center">
      <b>Users Table</b><br><br>
      <img src="https://github.com/user-attachments/assets/087b94b4-26c3-4701-bab1-c22a01059b2b" width="100%">
    </td>
  </tr>
</table>




# 🛠️ Teknologi

| Teknologi | Keterangan |
|------------|------------|
| 💙 Flutter | Framework Mobile |
| 🎯 Dart | Bahasa Pemrograman |
| 🟢 Supabase | Backend as a Service |
| 🔐 Supabase Auth | Authentication |
| 🗄️ PostgreSQL | Database |
| ☁️ Storage | Penyimpanan Gambar |
| 📱 Material Design 3 | UI Modern |


---

# 🚀 Instalasi

## 1️⃣ Clone Repository

```bash
git clone https://github.com/username/tabungan-qurban.git
```

Masuk ke folder project

```bash
cd tabungan-qurban
```

---

## 2️⃣ Install Dependency

```bash
flutter pub get
```

---

## 3️⃣ Konfigurasi Supabase

Buat file

```
.env
```

Isi dengan:

```env
SUPABASE_URL=YOUR_SUPABASE_URL
SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

---

## 4️⃣ Jalankan Aplikasi

```bash
flutter run
```

---

# 🗄️ Database

Contoh tabel utama:

## users

- id
- name
- email

## savings

- id
- user_id
- target_amount
- current_amount
- created_at

## transactions

- id
- saving_id
- amount
- description
- created_at

---

# 📦 Dependency

```yaml
dependencies:
  flutter:
    sdk: flutter

  supabase_flutter:
  flutter_dotenv:
  intl:
  provider:
  fl_chart:
  shared_preferences:
```

---

# 🌟 Alur Aplikasi

```text
Login/Register
        │
        ▼
   Dashboard
        │
        ├──────────────┐
        ▼              ▼
Tambah Tabungan   Riwayat
        │              │
        ▼              ▼
   Update Progress  Statistik
        │
        ▼
 Target Tercapai 🎉
```

---

# 🔒 Keamanan

- 🔐 Authentication menggunakan Supabase Auth
- ☁️ Database PostgreSQL
- 🛡️ Row Level Security (RLS)
- 🔑 Session Management
- 📡 HTTPS Connection

---

# 🎯 Roadmap

- ✅ Login
- ✅ Register
- ✅ Dashboard
- ✅ CRUD Tabungan
- ✅ Riwayat Transaksi
- ✅ Target Tabungan
- 🔄 Notifikasi Push
- 🔄 Multi Target Qurban
- 🔄 Export PDF
- 🔄 Dark Mode
- 🔄 Grafik Keuangan
- 🔄 Backup Cloud

---

# 🤝 Kontribusi

Kontribusi sangat terbuka!

1. 🍴 Fork repository
2. 🌿 Buat branch baru
3. 💻 Commit perubahan
4. 🚀 Push ke branch
5. 🎉 Buat Pull Request

---

# 💡 Motivasi

> _"Sebaik-baik amal adalah amal yang dilakukan secara istiqamah walaupun sedikit."_ 🤲

Semoga aplikasi ini dapat membantu mempersiapkan ibadah qurban dengan lebih mudah, terencana, dan penuh keberkahan. 🌙✨

---

# 👨‍💻 Developer

**Isnan Setiadi**

💼 Flutter Developer

📧 Email : isnanbusines@gmail.com

🌐 GitHub : https://github.com/NanTechID

---

# ⭐ Dukungan

Jika project ini bermanfaat, jangan lupa:

⭐ Star Repository

🍴 Fork Repository

🐛 Laporkan Bug

💡 Berikan Saran

---

<p align="center">
❤️ Dibuat dengan Flutter • Supabase • Semangat Berbagi • Untuk Kemudahan Berqurban 🐄🌙
</p>
