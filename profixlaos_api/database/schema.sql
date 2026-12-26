-- ============================================================================
-- ProfixLaos Complete MySQL Database Schema & Full Seed Data (15 Categories / 15 Technicians)
-- Database: papayashot_technic
-- Charset:  utf8mb4 / Collation: utf8mb4_unicode_ci
-- Thesis:   ແອັບພີເຄຊັ້ນ ProfixLaos ສຳລັບຄົ້ນຫາຊ່າງ, ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `papayashot_technic`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `papayashot_technic`;

DROP TABLE IF EXISTS `system_audit_logs`;
DROP TABLE IF EXISTS `loyalty_vouchers`;
DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `technician_reviews`;
DROP TABLE IF EXISTS `bookings`;
DROP TABLE IF EXISTS `technician_profiles`;
DROP TABLE IF EXISTS `service_categories`;
DROP TABLE IF EXISTS `users`;

-- ----------------------------------------------------------------------------
-- 1. Table: users (Customers, Technicians & System Admin)
-- ----------------------------------------------------------------------------
CREATE TABLE `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(120) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `phone` VARCHAR(40) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('customer', 'technician', 'admin') NOT NULL DEFAULT 'customer',
  `address` VARCHAR(255) NOT NULL DEFAULT 'ນະຄອນຫຼວງວຽງຈັນ',
  `avatar_url` VARCHAR(255) DEFAULT NULL,
  `cover_image_url` VARCHAR(255) DEFAULT NULL,
  `api_token` VARCHAR(128) DEFAULT NULL,
  `last_active_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_users_email` (`email`),
  KEY `idx_users_phone` (`phone`),
  KEY `idx_users_role` (`role`),
  KEY `idx_users_api_token` (`api_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Table: service_categories (15 ໝວດໝູ່ບໍລິການຊ່າງສ້ອມແປງບ້ານ)
-- ----------------------------------------------------------------------------
CREATE TABLE `service_categories` (
  `id` VARCHAR(32) NOT NULL,
  `name_lao` VARCHAR(100) NOT NULL,
  `name_en` VARCHAR(100) NOT NULL,
  `description_lao` VARCHAR(255) NOT NULL,
  `icon_name` VARCHAR(50) NOT NULL DEFAULT 'general',
  `color_hex` BIGINT UNSIGNED NOT NULL DEFAULT 4279858898,
  `sort_order` INT NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. Table: technician_profiles (15 ຊ່າງສ້ອມແປງມືອາຊີບ)
-- ----------------------------------------------------------------------------
CREATE TABLE `technician_profiles` (
  `id` VARCHAR(32) NOT NULL,
  `user_id` INT UNSIGNED NOT NULL,
  `category_id` VARCHAR(32) NOT NULL,
  `skills_json` JSON NOT NULL,
  `rating` DECIMAL(3,2) NOT NULL DEFAULT 4.80,
  `review_count` INT UNSIGNED NOT NULL DEFAULT 0,
  `completed_jobs` INT UNSIGNED NOT NULL DEFAULT 0,
  `starting_price_kip` INT UNSIGNED NOT NULL DEFAULT 100000,
  `district` VARCHAR(100) NOT NULL DEFAULT 'ເມືອງໄຊເສດຖາ',
  `province` VARCHAR(100) NOT NULL DEFAULT 'ນະຄອນຫຼວງວຽງຈັນ',
  `distance_km` DECIMAL(5,2) NOT NULL DEFAULT 2.50,
  `is_available` TINYINT(1) NOT NULL DEFAULT 1,
  `is_verified` TINYINT(1) NOT NULL DEFAULT 1,
  `bio_lao` TEXT NOT NULL,
  `experience_years` INT UNSIGNED NOT NULL DEFAULT 3,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tech_user` (`user_id`),
  KEY `idx_tech_category` (`category_id`),
  KEY `idx_tech_available` (`is_available`),
  CONSTRAINT `fk_tech_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tech_category` FOREIGN KEY (`category_id`) REFERENCES `service_categories` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. Table: technician_reviews (ດາວສະສົມ & ຣີວິວຈາກລູກຄ້າ)
-- ----------------------------------------------------------------------------
CREATE TABLE `technician_reviews` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `technician_id` VARCHAR(32) NOT NULL,
  `customer_name` VARCHAR(120) NOT NULL,
  `rating` DECIMAL(2,1) NOT NULL DEFAULT 5.0,
  `comment` TEXT NOT NULL,
  `date_text` VARCHAR(60) NOT NULL DEFAULT 'ມື້ນີ້',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_reviews_tech` (`technician_id`),
  CONSTRAINT `fk_reviews_tech` FOREIGN KEY (`technician_id`) REFERENCES `technician_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. Table: bookings (ການຈອງຊ່າງ, ສະຖານະງານ & ການຊຳລະເງິນ)
-- ----------------------------------------------------------------------------
CREATE TABLE `bookings` (
  `id` VARCHAR(32) NOT NULL,
  `customer_id` INT UNSIGNED NOT NULL,
  `customer_name` VARCHAR(120) NOT NULL,
  `customer_phone` VARCHAR(40) NOT NULL,
  `technician_id` VARCHAR(32) NOT NULL,
  `technician_name` VARCHAR(120) NOT NULL,
  `technician_phone` VARCHAR(40) NOT NULL,
  `category_name_lao` VARCHAR(100) NOT NULL,
  `problem_description` TEXT NOT NULL,
  `service_address` VARCHAR(255) NOT NULL,
  `scheduled_date` DATE NOT NULL,
  `scheduled_time_slot` VARCHAR(50) NOT NULL DEFAULT '09:00 - 11:00',
  `estimated_price_kip` INT UNSIGNED NOT NULL DEFAULT 150000,
  `status` ENUM('pending', 'accepted', 'on_the_way', 'in_progress', 'completed', 'rejected', 'cancelled') NOT NULL DEFAULT 'pending',
  `payment_method` ENUM('cash', 'bank_qr', 'wallet', 'e_wallet') NOT NULL DEFAULT 'bank_qr',
  `payment_status` ENUM('unpaid', 'paid') NOT NULL DEFAULT 'unpaid',
  `payment_reference` VARCHAR(80) DEFAULT NULL,
  `paid_at` DATETIME DEFAULT NULL,
  `technician_note` TEXT DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_bookings_customer` (`customer_id`),
  KEY `idx_bookings_technician` (`technician_id`),
  KEY `idx_bookings_status` (`status`),
  CONSTRAINT `fk_bookings_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bookings_technician` FOREIGN KEY (`technician_id`) REFERENCES `technician_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. Table: payments (ບັນຊີທຸລະກຳການຊຳລະເງິນ & ສະລິບໂອນ)
-- ----------------------------------------------------------------------------
CREATE TABLE `payments` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reference_code` VARCHAR(80) NOT NULL,
  `booking_id` VARCHAR(32) NOT NULL,
  `customer_name` VARCHAR(120) NOT NULL,
  `technician_name` VARCHAR(120) NOT NULL,
  `amount_kip` INT UNSIGNED NOT NULL,
  `payment_method` ENUM('cash', 'bank_qr', 'wallet', 'e_wallet') NOT NULL DEFAULT 'bank_qr',
  `status` ENUM('pending', 'confirmed', 'refunded') NOT NULL DEFAULT 'confirmed',
  `paid_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_payments_ref` (`reference_code`),
  KEY `idx_payments_booking` (`booking_id`),
  CONSTRAINT `fk_payments_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 7. Table: loyalty_vouchers (ບັດແລກຂອງລາງວັນສະສົມ 3–50 ຄັ້ງ)
-- ----------------------------------------------------------------------------
CREATE TABLE `loyalty_vouchers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `voucher_code` VARCHAR(60) NOT NULL,
  `customer_id` INT UNSIGNED NOT NULL,
  `customer_name` VARCHAR(120) NOT NULL,
  `gift_title_lao` VARCHAR(150) NOT NULL,
  `points_used` INT UNSIGNED NOT NULL,
  `is_handed_over` TINYINT(1) NOT NULL DEFAULT 0,
  `redeemed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_voucher_code` (`voucher_code`),
  CONSTRAINT `fk_voucher_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 8. Table: system_audit_logs (ປະຫວັດການເຄື່ອນໄຫວທັງໝົດສຳລັບ Admin ກວດສອບຍ້ອນຫຼັງ)
-- ----------------------------------------------------------------------------
CREATE TABLE `system_audit_logs` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `log_code` VARCHAR(64) NOT NULL,
  `event_type` VARCHAR(32) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `details` TEXT NOT NULL,
  `actor_name` VARCHAR(120) NOT NULL,
  `booking_id` VARCHAR(32) DEFAULT NULL,
  `amount_kip` INT UNSIGNED NOT NULL DEFAULT 0,
  `logged_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_audit_type` (`event_type`),
  KEY `idx_audit_time` (`logged_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SEED DATA: 15 Service Categories
-- ============================================================================
INSERT INTO `service_categories` (`id`, `name_lao`, `name_en`, `description_lao`, `icon_name`, `color_hex`, `sort_order`) VALUES
('cat_elec',    'ຊ່າງໄຟຟ້າ',                    'Electrical',                    'ສ້ອມແປງໄຟຟ້າລັດວົງຈອນ, ຕິດຕັ້ງດອກໄຟ, ຕູ້ຄອນໂທຣນ',                    'electrical', 4293284096, 1),
('cat_plumb',   'ຊ່າງປະປາ',                     'Plumbing',                      'ແກ້ໄຂທໍ່ນ້ຳຮົ່ວ, ທໍ່ຕັນ, ຕິດຕັ້ງປັ໊ມນ້ຳ ແລະ ອຸປະກອນຫ້ອງນ້ຳ',           'plumbing',   4278351805, 2),
('cat_ac',      'ຊ່າງແອ',                       'Air Conditioning',              'ລ້າງແອ, ເຕີມນ້ຳຢາແອ, ສ້ອມແປງແອບໍ່ເຢັນ ແລະ ຕິດຕັ້ງແອໃໝ່',               'ac',         4278223759, 3),
('cat_general', 'ສ້ອມແປງທົ່ວໄປ',                'General Home Repair',           'ສ້ອມແປງຝາ-ເພດານ, ປະຕູ, ກະແຈ ແລະ ວຽກສ້ອມແປງພາຍໃນບ້ານ',              'general',    4285143962, 4),
('cat_clean',   'ສ້ອມແປງ & ລ້າງຖັງນ້ຳ',          'Water Tank Maintenance',        'ສ້ອມແປງ-ລ້າງຖັງນ້ຳປະປາ, ກວດເຊັກລູກລອຍ ແລະ ລະບົບກອງນ້ຳ',              'plumbing',   4278217052, 5),
('cat_appl',    'ເຄື່ອງໃຊ້ໄຟຟ້າ',               'Home Appliances',               'ສ້ອມແປງຕູ້ເຢັນ, ເຄື່ອງຊັກຜ້າ, ໝໍ້ຕົ້ມນ້ຳຮ້ອນ ແລະ ເຄື່ອງຄົວເຮືອນ',      'appliance',  4281236786, 6),
('cat_alu',     'ຊ່າງອະລູມີນຽມ & ແກ້ວ',          'Aluminum & Glass',              'ຕິດຕັ້ງ ແລະ ສ້ອມແປງປະຕູ-ປ່ອງຢ້ຽມອະລູມີນຽມ, ແກ້ວ, ຜ້າມ່ານ',           'aluminum',   4279592384, 7),
('cat_paint',   'ຊ່າງທາສີ & ຝ້າ',               'Painting & Ceiling',            'ທາສີເຮືອນໃໝ່, ສ້ອມແປງຝາຮອຍແຕກ, ຕິດຕັ້ງເພດານຍິບຊັມ',                 'painting',   4287505578, 8),
('cat_carp',    'ຊ່າງໄມ້ & ເຟີນິເຈີ',           'Carpentry & Furniture',         'ປະກອບຕູ້, ຕຽງ, ໂຕະ, ສ້ອມແປງປະຕູໄມ້ ແລະ ງານໄມ້ທຸກຊະນິດ',             'carpentry',  4284301367, 9),
('cat_cctv',    'ກ້ອງວົງຈອນປິດ CCTV',           'CCTV & Security',               'ຕິດຕັ້ງ ແລະ ກວດເຊັກກ້ອງວົງຈອນປິດ, ສັນຍານກັນຂະໂມຍ',                  'cctv',       4280825235, 10),
('cat_roof',    'ຊ່າງຫຼັງຄາ & ກັນຊຶມ',           'Roofing & Waterproofing',       'ສ້ອມແປງຫຼັງຄາຮົ່ວ, ກັນຊຶມດາດຟ້າ, ຮາງນ້ຳຝົນ ແລະ ໂຄງຫຼັງຄາ',            'roof',       4291176488, 11),
('cat_weld',    'ຊ່າງຈອດເຫຼັກ & ສະແຕນເລດ',      'Welding & Metalwork',           'ຈອດປະຕູຮົ້ວເຫຼັກ, ກົງດັດ, ບັນໄດເຫຼັກ ແລະ ໂຄງສ້າງເຫຼັກ',                'welding',    4281812815, 12),
('cat_sofa',    'ຊ່າງຫຸ້ມເບາະ & ໂຊຟາ',           'Sofa & Upholstery Repair',      'ສ້ອມແປງໂຄງໂຊຟາ, ຫຸ້ມໜັງ-ຜ້າໂຊຟາໃໝ່ ແລະ ສ້ອມແປງລາງຜ້າກັ້ງ',          'sofa',       4278225275, 13),
('cat_garden',  'ຊ່າງລະບົບນ້ຳສວນ & ຮົ້ວບ້ານ',    'Garden Sprinkler & Fence',      'ຕິດຕັ້ງ-ສ້ອມແປງທໍ່ນ້ຳສະປຣິງເກີ, ໄຟສວນ ແລະ ສ້ອມແປງຮົ້ວອ້ອມບ້ານ',       'garden',     4281896508, 14),
('cat_lock',    'ຊ່າງກະແຈ & ປະຕູລ໊ອກ',           'Locksmith & Smart Lock',        'ເປີດກະແຈລ໊ອກ, ປ່ຽນລູກບິດປະຕູ ແລະ ຕິດຕັ້ງ Digital Door Lock',         'lock',       4294278144, 15);

-- ============================================================================
-- SEED DATA: Users (Customers, Admin & 15 Technicians) — password: '123456'
-- ============================================================================
INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password_hash`, `role`, `address`) VALUES
(1,  'ທ້າວ ສົມພອນ ວົງສາ',         'somphone@profixlaos.la',   '020 5555 1234', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'customer',   'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(2,  'ນາງ ດາລາວັນ ສີສຸວັນ',        'dalavan@profixlaos.la',    '020 7777 8899', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'customer',   'ບ້ານທາດຫຼວງກາງ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(3,  'ຜູ້ດູແລລະບົບ ProfixLaos',   'admin@profixlaos.la',      '020 9999 0000', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'admin',      'ສຳນັກງານໃຫຍ່ ProfixLaos, ນະຄອນຫຼວງວຽງຈັນ'),
(4,  'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ',        'khamphaeng@profixlaos.la', '020 9988 7766', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານດົງໂດກ, ເມືອງໄຊທານີ, ນະຄອນຫຼວງວຽງຈັນ'),
(5,  'ຊ່າງ ວິໄລສັກ ພົມມະຈັນ',      'vilaisack@profixlaos.la',  '020 5544 3322', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານສີສັດຕະນາກ, ເມືອງສີສັດຕະນາກ, ນະຄອນຫຼວງວຽງຈັນ'),
(6,  'ຊ່າງ ບຸນທະວີ ສີຫາລາດ',      'bounthavy@profixlaos.la',  '020 7788 9900', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານໂພນທັນ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(7,  'ຊ່າງ ພູວຽງ ແກ້ວມະນີ',        'phouvieng@profixlaos.la',  '020 2233 4455', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານຫັດສະດີ, ເມືອງຈັນທະບູລີ, ນະຄອນຫຼວງວຽງຈັນ'),
(8,  'ຊ່າງ ຈັນສຸກ ລ້າງຖັງນ້ຳ',     'chansouk@profixlaos.la',   '020 9111 2233', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານສີໄຄ, ເມືອງສີໂຄດຕະບອງ, ນະຄອນຫຼວງວຽງຈັນ'),
(9,  'ຊ່າງ ທະນູສິນ ວົງພະຈັນ',      'thanousin@profixlaos.la',  '020 5888 6677', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ບ້ານໜອງບອນ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(10, 'ຊ່າງ ສຸລິຍາ ອະລູມີນຽມ',      'souliya@profixlaos.la',    '020 5211 3344', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງຈັນທະບູລີ, ນະຄອນຫຼວງວຽງຈັນ'),
(11, 'ຊ່າງ ສົມສັກ ທາສີ & ຝ້າ',     'somsack@profixlaos.la',    '020 5322 4455', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(12, 'ຊ່າງ ຄຳສິງ ຊ່າງໄມ້',         'khamsing@profixlaos.la',   '020 5433 5566', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງສີໂຄດຕະບອງ, ນະຄອນຫຼວງວຽງຈັນ'),
(13, 'ຊ່າງ ອານຸສອນ CCTV',          'anousone@profixlaos.la',   '020 5544 6677', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງສີສັດຕະນາກ, ນະຄອນຫຼວງວຽງຈັນ'),
(14, 'ຊ່າງ ບຸນມີ ຫຼັງຄາ & ກັນຊຶມ',  'bounmy@profixlaos.la',     '020 5655 7788', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງໄຊທານີ, ນະຄອນຫຼວງວຽງຈັນ'),
(15, 'ຊ່າງ ແກ້ວມະນີ ຈອດເຫຼັກ',     'keomany@profixlaos.la',    '020 5766 8899', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງຫາດຊາຍຟອງ, ນະຄອນຫຼວງວຽງຈັນ'),
(16, 'ຊ່າງ ພອນທິບ ຫຸ້ມໂຊຟາ',       'phonethip@profixlaos.la',  '020 5877 9900', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງຈັນທະບູລີ, ນະຄອນຫຼວງວຽງຈັນ'),
(17, 'ຊ່າງ ແສງເພັດ ລະບົບສວນ',      'sengphet@profixlaos.la',   '020 5988 1122', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
(18, 'ຊ່າງ ວັນນະສິດ ກະແຈ & Smart',  'vannasith@profixlaos.la',  '020 5199 2233', '$2y$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B77UdFm', 'technician', 'ເມືອງສີສັດຕະນາກ, ນະຄອນຫຼວງວຽງຈັນ');

-- ============================================================================
-- SEED DATA: 15 Technicians
-- ============================================================================
INSERT INTO `technician_profiles`
(`id`, `user_id`, `category_id`, `skills_json`, `rating`, `review_count`, `completed_jobs`, `starting_price_kip`, `district`, `province`, `distance_km`, `is_available`, `is_verified`, `bio_lao`, `experience_years`) VALUES
('tech_01', 4,  'cat_elec',    '["ເດີນສາຍໄຟພາຍໃນບ້ານ", "ແກ້ໄຟຊ໊ອດ/ໄຟດັບ", "ຕິດຕັ້ງຕູ້ເບຣກເກີ"]',             4.90, 48, 142, 120000, 'ເມືອງໄຊທານີ',     'ນະຄອນຫຼວງວຽງຈັນ', 1.80, 1, 1, 'ຊ່າງໄຟຟ້າມືອາຊີບ ປະສົບການ 8 ປີ ຮັບປະກັນຄວາມປອດໄພ.', 8),
('tech_02', 5,  'cat_ac',      '["ລ້າງແອຕິດຝາ", "ເຕີມນ້ຳຢາແອ R32/R410", "ສ້ອມແປງແອບໍ່ເຢັນ"]',             4.80, 64, 210, 150000, 'ເມືອງສີສັດຕະນາກ', 'ນະຄອນຫຼວງວຽງຈັນ', 2.40, 1, 1, 'ບໍລິການລ້າງແອ ແລະ ສ້ອມແປງແອທຸກຍີ່ຫໍ້ ຮັບປະກັນ 30 ວັນ.', 6),
('tech_03', 6,  'cat_plumb',   '["ສ້ອມແປງທໍ່ນ້ຳຮົ່ວ", "ແກ້ທໍ່ຕັນ", "ຕິດຕັ້ງປັ໊ມນ້ຳອັດຕະໂນມັດ"]',             4.70, 31, 95,  100000, 'ເມືອງໄຊເສດຖາ',   'ນະຄອນຫຼວງວຽງຈັນ', 1.20, 1, 1, 'ຊ່ຽວຊານລະບົບນ້ຳປະປາພາຍໃນບ້ານ ແລະ ອາຄານ.', 5),
('tech_04', 7,  'cat_general', '["ສ້ອມແປງຝາ-ເພດານ", "ປ່ຽນບານພັບປະຕູ", "ສ້ອມແປງທົ່ວໄປ"]',                   4.90, 22, 68,  130000, 'ເມືອງຈັນທະບູລີ',   'ນະຄອນຫຼວງວຽງຈັນ', 3.60, 1, 1, 'ຊ່າງສ້ອມແປງທົ່ວໄປ ວຽກປານີດ ປະເມີນລາຄາຟຣີ.', 10),
('tech_05', 8,  'cat_clean',   '["ລ້າງຖັງນ້ຳປະປາ", "ກວດເຊັກລູກລອຍ", "ປ່ຽນໄສ້ກອງນ້ຳ"]',                     4.80, 35, 112, 180000, 'ເມືອງສີໂຄດຕະບອງ', 'ນະຄອນຫຼວງວຽງຈັນ', 2.90, 1, 1, 'ບໍລິການສ້ອມແປງ ແລະ ລ້າງຖັງນ້ຳສະອາດປອດໄພ.', 6),
('tech_06', 9,  'cat_appl',    '["ສ້ອມແປງຕູ້ເຢັນ", "ສ້ອມແປງເຄື່ອງຊັກຜ້າ", "ຕິດຕັ້ງເຄື່ອງທຳນ້ຳອຸ່ນ"]',         4.80, 37, 115, 140000, 'ເມືອງໄຊເສດຖາ',   'ນະຄອນຫຼວງວຽງຈັນ', 2.00, 1, 1, 'ຮັບສ້ອມແປງເຄື່ອງໃຊ້ໄຟຟ້າໃນຄົວເຮືອນທຸກຊະນິດ.', 9),
('tech_07', 10, 'cat_alu',     '["ປະຕູ-ປ່ອງຢ້ຽມອະລູມີນຽມ", "ປ່ຽນແກ້ວແຕກ", "ຕິດຕັ້ງມຸ້ງລວດ"]',              4.70, 18, 60,  160000, 'ເມືອງຈັນທະບູລີ',   'ນະຄອນຫຼວງວຽງຈັນ', 3.10, 1, 1, 'ຊ່ຽວຊານງານອະລູມີນຽມ ແລະ ແກ້ວມາດຕະຖານ.', 7),
('tech_08', 11, 'cat_paint',   '["ທາສີພາຍໃນ-ພາຍນອກ", "ສ້ອມຝາແຕກ", "ຕິດຕັ້ງຝ້າຍິບຊັມ"]',                    4.90, 29, 88,  200000, 'ເມືອງໄຊເສດຖາ',   'ນະຄອນຫຼວງວຽງຈັນ', 2.20, 1, 1, 'ທາສີເຮືອນໃໝ່ ແລະ ຝ້າເພດານ ວຽກລະອຽດ.', 8),
('tech_09', 12, 'cat_carp',    '["ສ້ອມປະຕູໄມ້", "ປະກອບຕູ້-ຕຽງ", "ສ້ອມເຟີນິເຈີ"]',                           4.60, 19, 54,  130000, 'ເມືອງສີໂຄດຕະບອງ', 'ນະຄອນຫຼວງວຽງຈັນ', 4.10, 1, 1, 'ຊ່າງໄມ້ ແລະ ເຟີນິເຈີ ປະສົບການ 7 ປີ.', 7),
('tech_10', 13, 'cat_cctv',    '["ຕິດຕັ້ງກ້ອງ CCTV", "ເຊື່ອມຕໍ່ເບິ່ງຜ່ານມືຖື", "ສັນຍານກັນຂະໂມຍ"]',           4.90, 41, 125, 250000, 'ເມືອງສີສັດຕະນາກ', 'ນະຄອນຫຼວງວຽງຈັນ', 2.70, 1, 1, 'ຕິດຕັ້ງກ້ອງວົງຈອນປິດຄົບຊຸດ ພ້ອມຕັ້ງຄ່າເບິ່ງຜ່ານມືຖື.', 6),
('tech_11', 14, 'cat_roof',    '["ສ້ອມຫຼັງຄາຮົ່ວ", "ກັນຊຶມດາດຟ້າ", "ປ່ຽນຮາງນ້ຳຝົນ"]',                        4.80, 26, 74,  220000, 'ເມືອງໄຊທານີ',     'ນະຄອນຫຼວງວຽງຈັນ', 3.90, 1, 1, 'ແກ້ໄຂຫຼັງຄາຮົ່ວ ແລະ ກັນຊຶມດາດຟ້າຖາວອນ.', 9),
('tech_12', 15, 'cat_weld',    '["ຈອດປະຕູຮົ້ວເຫຼັກ", "ກົງດັດປ່ອງຢ້ຽມ", "ໂຄງຫຼັງຄາເຫຼັກ"]',                  4.70, 21, 63,  180000, 'ເມືອງຫາດຊາຍຟອງ',  'ນະຄອນຫຼວງວຽງຈັນ', 5.20, 1, 1, 'ຮັບຈອດເຫຼັກ ແລະ ສະແຕນເລດ ແຂງແຮງທົນທານ.', 8),
('tech_13', 16, 'cat_sofa',    '["ຫຸ້ມໜັງ-ຜ້າໂຊຟາ", "ສ້ອມໂຄງໂຊຟາ", "ສ້ອມລາງຜ້າກັ້ງ"]',                     4.80, 16, 49,  190000, 'ເມືອງຈັນທະບູລີ',   'ນະຄອນຫຼວງວຽງຈັນ', 2.50, 1, 1, 'ຊ່າງຫຸ້ມເບາະໂຊຟາ ປ່ຽນໂຊຟາເກົ່າໃຫ້ງາມຄືໃໝ່.', 7),
('tech_14', 17, 'cat_garden',  '["ຕິດຕັ້ງສະປຣິງເກີ", "ໄຟສວນອັດຕະໂນມັດ", "ສ້ອມຮົ້ວບ້ານ"]',                    4.70, 14, 42,  150000, 'ເມືອງໄຊເສດຖາ',   'ນະຄອນຫຼວງວຽງຈັນ', 3.00, 1, 1, 'ຕິດຕັ້ງລະບົບຫົດນ້ຳສວນອັດຕະໂນມັດ ແລະ ສ້ອມຮົ້ວ.', 5),
('tech_15', 18, 'cat_lock',    '["ເປີດກະແຈລ໊ອກ 24h", "ປ່ຽນລູກບິດປະຕູ", "ຕິດຕັ້ງ Digital Door Lock"]',      4.90, 33, 108, 120000, 'ເມືອງສີສັດຕະນາກ', 'ນະຄອນຫຼວງວຽງຈັນ', 1.90, 1, 1, 'ບໍລິການຊ່າງກະແຈດ່ວນ ແລະ ຕິດຕັ້ງກະແຈດິຈິຕອນ.', 6);

-- ============================================================================
-- SEED DATA: Reviews, Bookings, Payments, Loyalty Vouchers & Audit Logs
-- ============================================================================
INSERT INTO `technician_reviews` (`technician_id`, `customer_name`, `rating`, `comment`, `date_text`) VALUES
('tech_01', 'ທ້າວ ສົມພອນ ວົງສາ',  5.0, 'ຊ່າງມາໄວ ເຮັດວຽກລະອຽດ ແກ້ບັນຫາໄຟດັບໃນເຮືອນໄດ້ໄວຫຼາຍ!', '2 ມື້ກ່ອນ'),
('tech_02', 'ນາງ ດາລາວັນ ສີສຸວັນ', 5.0, 'ລ້າງແອສະອາດຫຼາຍ ແອເຢັນໄວຄືໃໝ່ເລີຍ', '3 ມື້ກ່ອນ'),
('tech_03', 'ທ້າວ ສົມພອນ ວົງສາ',  5.0, 'ມາແກ້ທໍ່ນ້ຳຮົ່ວກ້ອງອ່າງລ້າງຈານ ຮຽບຮ້ອຍດີ', '5 ມື້ກ່ອນ'),
('tech_10', 'ນາງ ດາລາວັນ ສີສຸວັນ', 5.0, 'ຕິດຕັ້ງກ້ອງ CCTV ຊັດເຈນ ເບິ່ງຜ່ານໂທລະສັບໄດ້ທັນທີ', '1 ອາທິດກ່ອນ');

INSERT INTO `bookings`
(`id`, `customer_id`, `customer_name`, `customer_phone`, `technician_id`, `technician_name`, `technician_phone`, `category_name_lao`, `problem_description`, `service_address`, `scheduled_date`, `scheduled_time_slot`, `estimated_price_kip`, `status`, `payment_method`, `payment_status`, `payment_reference`, `paid_at`, `technician_note`) VALUES
('BK-2026-001', 1, 'ທ້າວ ສົມພອນ ວົງສາ',  '020 5555 1234', 'tech_01', 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ',   '020 9988 7766', 'ຊ່າງໄຟຟ້າ', 'ເບຣກເກີໄຟຊັ້ນ 2 ຕົກເລື້ອຍໆ ເວລາເປີດເຄື່ອງທຳນ້ຳອຸ່ນ', 'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ', CURDATE() + INTERVAL 1 DAY, '09:00 - 11:00', 150000, 'pending',     'bank_qr', 'unpaid', NULL, NULL, NULL),
('BK-2026-002', 1, 'ທ້າວ ສົມພອນ ວົງສາ',  '020 5555 1234', 'tech_02', 'ຊ່າງ ວິໄລສັກ ພົມມະຈັນ', '020 5544 3322', 'ຊ່າງແອ',    'ລ້າງແອຫ້ອງຮັບແຂກ 2 ໜ່ວຍ ແລະ ກວດເຊັກນ້ຳຢາແອ',     'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ', CURDATE(),                  '13:30 - 15:30', 300000, 'accepted',    'bank_qr', 'paid',   'LAOQR-2026-002', NOW(), 'ຮັບຊາບເຈົ້າ ຊ່າງຈະເຂົ້າໄປຕາມໂມງນັດໝາຍ'),
('BK-2026-003', 2, 'ນາງ ດາລາວັນ ສີສຸວັນ', '020 7777 8899', 'tech_01', 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ',   '020 9988 7766', 'ຊ່າງໄຟຟ້າ', 'ຕິດຕັ້ງໂຄມໄຟເພດານໃໝ່ 4 ຈຸດ ແລະ ປ່ຽນສະວິດໄຟຫ້ອງຄົວ', 'ບ້ານທາດຫຼວງກາງ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ', CURDATE(),                  '14:00 - 16:00', 220000, 'in_progress', 'bank_qr', 'paid',   'LAOQR-2026-003', NOW(), 'ກຳລັງເດີນສາຍໄຟ ແລະ ຕິດຕັ້ງໂຄມໄຟຈຸດທີ 3'),
('BK-2026-004', 1, 'ທ້າວ ສົມພອນ ວົງສາ',  '020 5555 1234', 'tech_03', 'ຊ່າງ ບຸນທະວີ ສີຫາລາດ', '020 7788 9900', 'ຊ່າງປະປາ',  'ປ່ຽນກ໊ອກນ້ຳອ່າງລ້າງຈານ ແລະ ແກ້ທໍ່ນ້ຳຮົ່ວຊຶມ',      'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ', CURDATE() - INTERVAL 5 DAY, '10:00 - 11:30', 120000, 'completed',   'cash',    'paid',   'CASH-2026-004',  NOW() - INTERVAL 5 DAY, 'ປ່ຽນກ໊ອກນ້ຳ ແລະ ພັນກຽວທໍ່ໃໝ່ຮຽບຮ້ອຍ');

INSERT INTO `payments` (`reference_code`, `booking_id`, `customer_name`, `technician_name`, `amount_kip`, `payment_method`, `status`) VALUES
('LAOQR-2026-002', 'BK-2026-002', 'ທ້າວ ສົມພອນ ວົງສາ',  'ຊ່າງ ວິໄລສັກ ພົມມະຈັນ', 300000, 'bank_qr', 'confirmed'),
('LAOQR-2026-003', 'BK-2026-003', 'ນາງ ດາລາວັນ ສີສຸວັນ', 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ',   220000, 'bank_qr', 'confirmed'),
('CASH-2026-004',  'BK-2026-004', 'ທ້າວ ສົມພອນ ວົງສາ',  'ຊ່າງ ບຸນທະວີ ສີຫາລາດ', 120000, 'cash',    'confirmed');

INSERT INTO `loyalty_vouchers` (`voucher_code`, `customer_id`, `customer_name`, `gift_title_lao`, `points_used`, `is_handed_over`) VALUES
('PROFIX-VIP-001', 1, 'ທ້າວ ສົມພອນ ວົງສາ', 'ຄູປອງສ່ວນຫຼຸດ 15% (ລະດັບ 3 ຄັ້ງ)', 3, 1);

INSERT INTO `system_audit_logs` (`log_code`, `event_type`, `title`, `details`, `actor_name`, `booking_id`, `amount_kip`) VALUES
('LOG-2026-001', 'booking',  'ຈອງຊ່າງໃໝ່ #BK-2026-001 (ຊ່າງໄຟຟ້າ)',   'ລູກຄ້າ: ທ້າວ ສົມພອນ ວົງສາ ➔ ຊ່າງ ຄຳແພງ ໄຊຍະວົງ',   'ທ້າວ ສົມພອນ ວົງສາ',  'BK-2026-001', 150000),
('LOG-2026-002', 'payment',  'ຊຳລະເງິນແລ້ວ #BK-2026-002 (ໂອນ QR)',    'ລະຫັດອ້າງອີງ: LAOQR-2026-002 • 300,000 ກີບ',          'ທ້າວ ສົມພອນ ວົງສາ',  'BK-2026-002', 300000),
('LOG-2026-003', 'status',   'ອັບເດດສະຖານະ #BK-2026-003: ກຳລັງດຳເນີນງານ', 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ ກຳລັງປະຕິບັດງານໜ້າງານ',      'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ', 'BK-2026-003', 220000),
('LOG-2026-004', 'rating',   'ລູກຄ້າໃຫ້ດາວ 5/5 ★ ➔ ຊ່າງ ບຸນທະວີ',     'ບັນທຶກດາວສະສົມຖາວອນ & +1 ຄະແນນສະສົມລູກຄ້າ',          'ທ້າວ ສົມພອນ ວົງສາ',  'BK-2026-004', 120000);

SET FOREIGN_KEY_CHECKS = 1;
