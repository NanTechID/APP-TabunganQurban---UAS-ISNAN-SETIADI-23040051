# 🚀 Quick Start Guide - Supabase Authentication

## ⚡ 5-Step Setup

### Step 1️⃣ Execute SQL Script in Supabase
```
1. Go to: https://app.supabase.com
2. Open project: jihucyprhzbitrrnkivx
3. Click: SQL Editor → New Query
4. Copy entire SUPABASE_SETUP.sql
5. Paste and click: Run / Execute ▶️
```

### Step 2️⃣ Verify Tables Created
In Supabase Table Editor, confirm:
- ✅ `families` (5 records)
- ✅ `transactions` (13 records)
- ✅ `announcements` (3 records)
- ✅ `users` (1 admin + 5 users)

### Step 3️⃣ Dependencies Already Updated
```bash
✅ pubspec.yaml - supabase_flutter: ^2.5.0
✅ lib/main.dart - Supabase initialized
✅ lib/screens/login_screen.dart - Auth integrated
✅ flutter pub get - Already run
```

### Step 4️⃣ Run Flutter App
```bash
cd "d:\dev\Android2\Praktikum 2 app qurban"
flutter run
```

### Step 5️⃣ Test Login Credentials

#### 🔑 Admin Login
| Field | Value |
|-------|-------|
| Tab | Admin Masjid |
| Username | `admin` |
| Password | `admin123` |
| Button | MASUK SECARA AMAN |

**Expected Result:** ✅ Dashboard Admin loaded with greeting message

#### 👨‍👩‍👧‍👦 User Login (Try any of these)

| Username | Phone | Password |
|----------|-------|----------|
| slamet | 08123456789 | password123 |
| budi | 08234567890 | password123 |
| ahmad | 08345678901 | password123 |
| siti | 08456789012 | password123 |
| yusuf | 08567890123 | password123 |

**Field:** No. HP / Nama (enter either phone or username)  
**Expected Result:** ✅ Dashboard User loaded with family data

---

## 🔍 What Changed

### Database Layer
```
✨ NEW: users table with 6 test accounts
   - 1 admin (admin/admin123)
   - 5 users (linked to families by phone)
```

### Application Layer
```
✨ Login Screen now queries Supabase users table
   - Admin: username + password lookup
   - User: phone/username lookup
   - Last login tracking
   - Full name display in success message

✨ Loading indicator during auth
   - Button disabled during request
   - Spinner shown to user
```

### Dependencies
```
✨ Added: supabase_flutter: ^2.5.0
✨ Initialized in: main.dart
✨ Used in: login_screen.dart
```

---

## 📱 Demo Shortcuts (Updated)

The demo buttons now **auto-fill form fields** instead of instant login:

| Button | Action |
|--------|--------|
| Admin (admin/admin123) | Fills admin credentials, switches to admin tab |
| Slamet (08123456789) | Fills phone, switches to user tab |
| Budi (08234567890) | Fills phone, switches to user tab |
| Ahmad (08345678901) | Fills phone, switches to user tab |

**Note:** Still need to click SUBMIT button to authenticate with Supabase

---

## ✅ Verification Checklist

After Step 1-3:
- [ ] SQL script executed in Supabase
- [ ] All 4 tables visible in Table Editor
- [ ] Admin user visible in users table
- [ ] 5 regular users visible in users table
- [ ] `flutter pub get` completed without errors

After Step 4-5:
- [ ] App starts without errors
- [ ] Login screen appears
- [ ] Can enter credentials
- [ ] Submit button shows loading spinner during auth
- [ ] Admin login works → Dashboard Admin
- [ ] User login works → Dashboard User
- [ ] Success message shows user's full name
- [ ] Invalid credentials show error message

---

## 🔐 How It Works

### Login Flow (Admin)
```
User enters username/password
↓
Click "MASUK SECARA AMAN"
↓
App queries: SELECT * FROM users 
  WHERE username='admin' 
    AND password='admin123' 
    AND role='admin'
↓
Record found? 
  → Update last_login timestamp
  → Call provider.loginAsAdmin()
  → Show "Selamat datang, Admin Masjid Al-Falah!"
  → Navigate to Admin Dashboard
↓
Record NOT found?
  → Show error: "Username atau password Admin salah!"
  → Stay on login screen
```

### Login Flow (User)
```
User enters phone (08123456789) or username (slamet)
↓
Click "MASUK KE TABUNGAN"
↓
App queries: SELECT * FROM users 
  WHERE role='user' 
    AND (phone='08123456789' OR username='slamet')
↓
Record found?
  → Get phone from user record
  → Update last_login timestamp
  → Query families table by phone
  → Call provider.loginAsFamily(phone)
  → Show "Selamat datang, H. Slamet Rahardjo!"
  → Navigate to User Dashboard with family data
↓
Record NOT found?
  → Show error: "Username / No. HP tidak terdaftar!"
  → Stay on login screen
```

---

## 🐛 Troubleshooting

### Error: "Could not find package supabase_flutter"
**Solution:** 
```bash
flutter pub get
flutter clean
flutter pub get
```

### Error: "Connection refused" at login
**Solution:** Check that:
- Supabase table `users` created successfully
- SQL script executed completely (no errors)
- Internet connection is active
- Supabase project is active

### Error: "Invalid credentials"
**Solution:** Verify you're using:
- Admin: `admin` / `admin123`
- User: one of the 5 users listed above
- Password is case-sensitive

### Button doesn't respond
**Solution:** Likely still loading. Wait for spinner to complete.

---

## 📚 Documentation Files

| File | Purpose |
|------|---------|
| `SUPABASE_SETUP.sql` | SQL script with all 4 tables + sample data |
| `SUPABASE_SETUP_GUIDE.md` | Detailed setup & schema documentation |
| `AUTHENTICATION_INTEGRATION_SUMMARY.md` | Complete technical summary of changes |
| `QUICK_START.md` | This file - quick reference |

---

## 🎯 Next Steps (Optional)

After testing basic auth, you can:

1. **Add real users** - Add more rows to `users` table in Supabase
2. **Update family links** - Ensure phone numbers match between tables
3. **Hash passwords** - Replace plaintext with bcrypt before production
4. **Add email verification** - Use Supabase Auth for email-based signup
5. **Enable RLS** - Add Row Level Security policies for data privacy
6. **Setup profiles** - Link users to additional profile data

---

## 💾 Files Modified

✏️ SUPABASE_SETUP.sql
✏️ pubspec.yaml  
✏️ lib/main.dart
✏️ lib/screens/login_screen.dart
✏️ SUPABASE_SETUP_GUIDE.md
📄 AUTHENTICATION_INTEGRATION_SUMMARY.md
📄 QUICK_START.md (this file)

---

## ✨ You're All Set! 🎉

Everything is configured and ready to test. Just execute the SQL script and run the app!

**Questions?** Check the other documentation files for detailed information.

