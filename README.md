# ProfixLaos — ແອັບພລິເຄຊັ້ນຄົ້ນຫາຊ່າງ ແລະ ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ

**ProfixLaos** is a full-stack home repair & maintenance service booking platform built for Laos, featuring a **Flutter** cross-platform app (Android / Web / Desktop), a **PHP 8 + MySQL** REST API, and **Firebase Realtime Database** live synchronization.

---

## Key Features

- **3 User Roles:**
  - **Customer (ລູກຄ້າ):** Browse 15 service categories, search technicians by province/district/skill, book appointments with double-booking prevention, track live status & GPS, pay via Cash / Bank QR / E-Wallet, rate technicians, and redeem Loyalty Gift Vouchers.
  - **Technician (ຊ່າງສ້ອມແປງ):** 4-step Partner Registration with Admin 6-digit approval code, toggle availability, accept/reject/update job status (`pending` → `accepted` → `on_the_way` → `in_progress` → `completed`).
  - **Admin (ຜູ້ດູແລລະບົບ):** Live activity dashboard, user & technician directory, technician approval management, review & payment audits, loyalty voucher handover tracking, and category management.
- **Trilingual Support:** Lao (`lo`), Thai (`th`), and English (`en`) with Light & Dark themes.
- **18 Provinces & 148 Districts:** Complete Lao administrative address picker.

---

## Project Structure

```text
├── flutter_application_1/          # Flutter mobile & web application
│   ├── lib/
│   │   ├── core/                   # API config, HTTP client, localization, theme
│   │   ├── models/                 # User, Technician, Category, Booking models
│   │   ├── providers/              # Auth, Technician, Booking state providers
│   │   ├── screens/                # Auth, Customer, Technician, Admin, Profile UI
│   │   ├── services/               # REST API, Mock data, Firebase & GPS services
│   │   └── widgets/                # Reusable UI components & Lao address picker
│   └── test/                       # Widget tests
├── profixlaos_api/                 # PHP 8+ & MySQL REST API backend
│   ├── api/                        # Direct .php endpoints (auth, categories, technicians, bookings)
│   ├── config/                     # PDO database connection & CORS headers
│   ├── controllers/                # AuthController, CategoryController, TechnicianController, BookingController
│   ├── database/schema.sql         # Full MySQL schema & 15-category/15-technician seed data
│   ├── helpers/                    # Bearer token auth & JSON response helpers
│   ├── public/                     # Swagger UI (docs.php) & OpenAPI spec (swagger.json)
│   └── index.php                   # Clean REST router
└── ProfixLaos_Postman_Collection.json
```

---

## Quick Start

### 1. Backend (`profixlaos_api`)
1. Copy `profixlaos_api` to your web server root (e.g. `C:\xampp\htdocs\profixlaos_api`).
2. Import `profixlaos_api/database/schema.sql` into MySQL (`papayashot_technic`).
3. Copy `profixlaos_api/.env.example` to `profixlaos_api/.env` and update your database credentials.
4. Open Swagger UI at `http://localhost/profixlaos_api/public/docs.php`.

### 2. Flutter App (`flutter_application_1`)
1. Configure `flutter_application_1/lib/core/config/api_config.dart` (`useMockData` and `baseUrl`).
2. Run:
   ```bash
   cd flutter_application_1
   flutter pub get
   flutter run
   ```
