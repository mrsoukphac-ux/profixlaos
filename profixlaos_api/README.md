# ProfixLaos REST API (`profixlaos_api`)

Complete PHP 8+ & MySQL (`utf8mb4_unicode_ci`) REST API for **ProfixLaos** (ແອັບພລິເຄຊັນຄົ້ນຫາຊ່າງ ແລະ ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ), built to connect directly with the Flutter mobile app in `../flutter_application_1`.

---

## 1. Folder Structure

```text
profixlaos_api/
├── .env.example                       # Environment template for DB credentials
├── .htaccess                          # Apache URL rewriting & Authorization header passthrough
├── index.php                          # Clean REST router (/api/auth/login, /api/bookings/{id}/status, etc.)
├── config/
│   ├── database.php                   # PDO MySQL connection (ATTR_EMULATE_PREPARES => false, utf8mb4)
│   └── cors.php                       # CORS headers & OPTIONS preflight handler
├── helpers/
│   ├── response.php                   # Unified JSON response envelope {"success", "message", "data"}
│   └── auth.php                       # Bearer token generator & authentication middleware
├── controllers/
│   ├── AuthController.php             # Register, Login, and Profile endpoints
│   ├── CategoryController.php         # Service categories listing
│   ├── TechnicianController.php       # Technician search, filter, detail, and availability toggle
│   └── BookingController.php          # Create booking, list bookings, and update status
├── api/                               # Direct .php script endpoints (works even without mod_rewrite)
│   ├── auth/
│   │   ├── login.php
│   │   ├── register.php
│   │   └── profile.php
│   ├── categories/
│   │   └── list.php
│   ├── technicians/
│   │   ├── list.php
│   │   ├── detail.php
│   │   └── availability.php
│   └── bookings/
│       ├── list.php
│       ├── create.php
│       └── update_status.php
├── database/
│   └── schema.sql                     # Full MySQL schema + Lao seed data (users, categories, technicians, bookings)
└── public/
    ├── swagger.json                   # OpenAPI 3.0 specification
    └── docs.php                       # Interactive Swagger UI documentation page
```

---

## 2. Database Setup (`papayashot_technic`)

1. Open **phpMyAdmin**, **MySQL Workbench**, or the MySQL CLI.
2. Import [`database/schema.sql`](./database/schema.sql):
   ```bash
   mysql -u papayashot_technic -p papayashot_technic < database/schema.sql
   ```
   *(Note: If you are on shared hosting such as cPanel/DirectAdmin where the database `papayashot_technic` already exists, select `papayashot_technic` in phpMyAdmin and import `database/schema.sql`.)*
3. Copy `.env.example` to `.env` inside `profixlaos_api/` and set your MySQL password:
   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_DATABASE=papayashot_technic
   DB_USERNAME=papayashot_technic
   DB_PASSWORD=YOUR_ACTUAL_DB_PASSWORD
   APP_ENV=production
   APP_DEBUG=false
   ```

---

## 3. Running Locally or on Hosting

### Option A: XAMPP / WAMP / Laragon / Shared Hosting (Apache)
1. Copy or symlink the `profixlaos_api` folder into your web root (e.g., `C:\xampp\htdocs\profixlaos_api` or `public_html/profixlaos_api`).
2. Open Swagger UI in your browser:
   - `http://localhost/profixlaos_api/public/docs.php`

### Option B: PHP Built-in Server
From inside the `profixlaos_api` directory, run:
```bash
php -S 0.0.0.0:8000 index.php
```
- Swagger UI: `http://localhost:8000/public/docs.php`
- API Base URL: `http://localhost:8000/api`

---

## 4. Supported REST Endpoints

Both **clean REST routes** (via `.htaccess` / `index.php`) and **direct `.php` script paths** work out of the box:

| Feature | Clean REST Route | Direct PHP Script Path |
| :--- | :--- | :--- |
| **Register** | `POST /api/auth/register` | `POST /api/auth/register.php` |
| **Login** | `POST /api/auth/login` | `POST /api/auth/login.php` |
| **Profile** | `GET / PUT /api/auth/profile` | `GET / PUT /api/auth/profile.php` |
| **Categories** | `GET /api/categories` | `GET /api/categories/list.php` |
| **Technicians List** | `GET /api/technicians?category_id=&q=&available=` | `GET /api/technicians/list.php` |
| **Technician Detail** | `GET /api/technicians/{id}` | `GET /api/technicians/detail.php?id=tech_01` |
| **Technician Availability** | `PUT /api/technicians/availability` | `PUT /api/technicians/availability.php` |
| **Create Booking** | `POST /api/bookings` | `POST /api/bookings/create.php` |
| **List Bookings** | `GET /api/bookings?customer_id=&technician_id=&status=` | `GET /api/bookings/list.php` |
| **Update Booking Status** | `PATCH /api/bookings/{id}/status` | `PUT /api/bookings/update_status.php` |

### Seeded Test Accounts (Password: `123456`)
- **Customer (`customer`)**: `somphone@profixlaos.la` (or `020 5555 1234`)
- **Technician (`technician`)**: `khamphaeng@profixlaos.la` (or `020 9988 7766`, linked to `tech_01`)

---

## 5. Connecting the Flutter App (`flutter_application_1`)

1. In the Flutter app, either:
   - Edit `lib/core/config/api_config.dart`:
     ```dart
     static bool useMockData = false;
     static String baseUrl = 'http://10.0.2.2/profixlaos_api/api'; // Android Emulator
     ```
   - Or open the app → go to **ໂປຣໄຟລ໌ (Profile)** → tap **ຕັ້ງຄ່າເຊີບເວີ REST API / Mock Mode** → switch off **Mock Mode** and enter your `baseUrl`:
     - **Android Emulator (Apache)**: `http://10.0.2.2/profixlaos_api/api`
     - **Android Emulator (PHP built-in server on port 8000)**: `http://10.0.2.2:8000/api`
     - **Windows / Web / iOS Simulator**: `http://localhost/profixlaos_api/api`
     - **Real Hosting**: `https://yourdomain.com/profixlaos_api/api`
