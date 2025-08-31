# StokQ Frontend (Flutter)

StokQ adalah aplikasi mobile untuk manajemen stok sederhana yang dibangun dengan Flutter. Aplikasi ini berkomunikasi dengan backend API StokQ untuk mengelola produk dan transaksi stok.

## Fitur Aplikasi

- 🔐 **Autentikasi** - Login dan Register pengguna
- 📱 **Dashboard** - Ringkasan total produk, stok rendah, dan nilai inventori
- 📦 **Manajemen Produk** - Tambah, edit, hapus produk
- 🔍 **Pencarian** - Cari produk berdasarkan nama atau SKU
- 📊 **Manajemen Stok** - Stock In dan Stock Out dengan validasi
- 🎨 **UI/UX Modern** - Interface yang bersih dan mudah digunakan

## Teknologi yang Digunakan

- **Flutter 3.10+** - UI Framework
- **Dart** - Programming Language
- **Provider** - State Management
- **Dio** - HTTP Client untuk API calls
- **SharedPreferences** - Local storage untuk token
- **Material Design 3** - UI Components

## Struktur Proyek

```
lib/
├── api/                 # Service layer untuk komunikasi API
│   └── api_service.dart
├── models/              # Data models
│   ├── user.dart
│   ├── product.dart
│   └── api_response.dart
├── providers/           # State management dengan Provider
│   ├── auth_provider.dart
│   └── product_provider.dart
├── screens/             # UI Screens
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── product_list_screen.dart
│   └── product_form_screen.dart
├── widgets/             # Reusable widgets
│   ├── custom_form_field.dart
│   └── product_card.dart
├── utils/              # Utilities dan helpers
│   ├── constants.dart
│   └── helpers.dart
└── main.dart           # Entry point aplikasi
```

## Instalasi dan Setup

### 1. Prerequisites

- Flutter SDK 3.10 atau lebih baru
- Dart SDK
- Android Studio / VS Code
- Android device atau emulator
- Backend StokQ harus sudah berjalan

### 2. Clone dan Setup

```bash
# Clone repository
git clone <repository-url>
cd stokq_frontend

# Install dependencies
flutter pub get
```

### 3. Konfigurasi

Edit file `lib/utils/constants.dart` untuk mengatur URL backend:

```dart
class AppConstants {
  // Ganti dengan IP/URL backend Anda
  static const String baseUrl = 'http://192.168.1.100:8080/api/v1';
  // ...
}
```

**Note:** Untuk testing di emulator Android, gunakan `http://10.0.2.2:8080/api/v1`

### 4. Running the App

```bash
# Debug mode
flutter run

# Release mode
flutter run --release

# Build APK
flutter build apk
```

## API Integration

Aplikasi terintegrasi penuh dengan backend StokQ melalui REST API:

### Authentication Endpoints
- `POST /auth/register` - Register pengguna baru
- `POST /auth/login` - Login pengguna

### Product Endpoints
- `GET /products` - Ambil semua produk
- `POST /products` - Tambah produk baru
- `PUT /products/:id` - Update produk
- `DELETE /products/:id` - Hapus produk

### Stock Endpoints
- `POST /stock/in` - Tambah stok
- `POST /stock/out` - Kurangi stok

## Fitur Unggulan

### 1. Real-time Search
Search products by name or SKU with instant results

### 2. JWT Token Management
Auto-attach token to API requests with automatic logout on token expiry

### 3. Currency Formatting
Format prices in Indonesian Rupiah format

### 4. Low Stock Alert
Visual indicators for products with low stock (≤5 items)

## Error Handling

Aplikasi memiliki error handling yang komprehensif:

- **Network Errors**: Timeout, connection failed
- **HTTP Errors**: 400, 401, 404, 500, etc.
- **Validation Errors**: Form validation dengan pesan error
- **Business Logic Errors**: Stok tidak cukup, SKU duplicate

## Build untuk Production

```bash
# Build APK (Android)
flutter build apk --release

# Build App Bundle (untuk Play Store)
flutter build appbundle --release
```

## Troubleshooting

### 1. Connection Issues
- Pastikan backend sudah berjalan
- Check URL di `constants.dart`
- Untuk emulator Android gunakan `10.0.2.2` bukan `localhost`

### 2. Token Expired
- Aplikasi akan auto-logout dan redirect ke login
- Token disimpan di SharedPreferences

### 3. Build Issues
```bash
# Clear cache
flutter clean
flutter pub get

# Reset build
flutter clean
flutter build apk
```

---

**StokQ Mobile App v1.0.0** - Built with ❤️ using Flutter
