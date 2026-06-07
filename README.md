# 🍽️ Resep Masakanku — Flutter + Firebase

Aplikasi catatan resep masakan pribadi berbasis Flutter dengan Firebase Authentication dan Cloud Firestore.

---

## 📁 Struktur File

```
lib/
├── main.dart              → Entry point, routing auth
├── firebase_options.dart  → Konfigurasi Firebase
├── auth_screen.dart       → Halaman Login & Register
├── home_screen.dart       → Daftar resep + detail
└── add_resep_screen.dart  → Form tambah resep baru
```

---

## 🔧 Setup

### 1. Tambahkan dependency di `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
```

Lalu jalankan:
```bash
flutter pub get
```

### 2. Firestore Rules

Buka Firebase Console → Firestore → Rules, ubah jadi:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /resep/{docId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null;
    }
  }
}
```

### 3. Aktifkan Cloud Firestore

Firebase Console → Build → Firestore Database → Create Database → pilih mode **Production**.

### 4. Aktifkan Authentication

Firebase Console → Build → Authentication → Sign-in method → aktifkan **Email/Password**.

---

## ✨ Fitur Aplikasi

| Fitur | Keterangan |
|---|---|
| Login & Register | Email + password dengan validasi |
| Tambah Resep | Form: nama, kategori, bahan, langkah |
| Lihat Daftar Resep | Real-time dari Firestore, hanya milik user sendiri |
| Detail Resep | Bottom sheet dengan info lengkap |
| Hapus Resep | Konfirmasi sebelum hapus |
| Logout | Konfirmasi sebelum keluar |

---

## 📦 Struktur Data Firestore

Collection: `resep`

```json
{
  "namaResep": "Nasi Goreng Spesial",
  "kategori": "Makan Siang",
  "bahan": "- 200 gram nasi\n- 2 butir telur",
  "langkah": "1. Panaskan minyak\n2. Tumis bawang",
  "userId": "uid_user_firebase",
  "email": "user@email.com",
  "createdAt": Timestamp
}
```

---

