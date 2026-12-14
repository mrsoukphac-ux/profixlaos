<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../helpers/auth.php';

class AuthController
{
    /**
     * Format user row to match Flutter UserModel.fromJson
     */
    public static function formatUser(array $row): array
    {
        return [
            'id'            => (string)$row['id'],
            'name'          => (string)$row['name'],
            'email'         => (string)$row['email'],
            'phone'         => (string)$row['phone'],
            'role'          => (string)$row['role'],
            'address'       => (string)($row['address'] ?? 'ນະຄອນຫຼວງວຽງຈັນ'),
            'avatar_url'    => $row['avatar_url'] ?? null,
            'technician_id' => $row['technician_id'] ?? null,
        ];
    }

    /**
     * POST /api/auth/register (or /api/auth/register.php)
     */
    public static function register(): never
    {
        $body = ApiResponse::getJsonBody();
        $name = trim((string)($body['name'] ?? ''));
        $email = trim((string)($body['email'] ?? ''));
        $phone = trim((string)($body['phone'] ?? ''));
        $password = (string)($body['password'] ?? '');
        $role = strtolower(trim((string)($body['role'] ?? 'customer')));
        $address = trim((string)($body['address'] ?? 'ນະຄອນຫຼວງວຽງຈັນ'));
        $categoryId = trim((string)($body['category_id'] ?? 'cat_elec'));

        if ($name === '' || $email === '' || $phone === '' || strlen($password) < 4) {
            ApiResponse::error('ກະລຸນາປ້ອນຂໍ້ມູນໃຫ້ຄົບຖ້ວນ (ຊື່, ອີເມວ, ເບີໂທ ແລະ ລະຫັດຜ່ານຢ່າງໜ້ອຍ 4 ຕົວອັກສອນ)', 400);
        }

        if (!in_array($role, ['customer', 'technician'], true)) {
            $role = 'customer';
        }

        $db = Database::getConnection();

        // Check existing email
        $checkStmt = $db->prepare('SELECT id FROM users WHERE email = :email LIMIT 1');
        $checkStmt->execute([':email' => $email]);
        if ($checkStmt->fetch() !== false) {
            ApiResponse::error('ອີເມວນີ້ຖືກໃຊ້ລົງທະບຽນແລ້ວ (Email already registered)', 409);
        }

        $passwordHash = password_hash($password, PASSWORD_BCRYPT);

        $db->beginTransaction();
        try {
            $insertStmt = $db->prepare('
                INSERT INTO users (name, email, phone, password_hash, role, address)
                VALUES (:name, :email, :phone, :password_hash, :role, :address)
            ');
            $insertStmt->execute([
                ':name'          => $name,
                ':email'         => $email,
                ':phone'         => $phone,
                ':password_hash' => $passwordHash,
                ':role'          => $role,
                ':address'       => $address !== '' ? $address : 'ນະຄອນຫຼວງວຽງຈັນ',
            ]);

            $userId = (int)$db->lastInsertId();
            $technicianId = null;

            // If user registered as technician, automatically create a technician profile
            if ($role === 'technician') {
                $technicianId = 'tech_' . str_pad((string)$userId, 2, '0', STR_PAD_LEFT);
                $techStmt = $db->prepare('
                    INSERT INTO technician_profiles
                    (id, user_id, category_id, skills_json, rating, review_count, completed_jobs, starting_price_kip, district, province, distance_km, is_available, is_verified, bio_lao, experience_years)
                    VALUES (:id, :user_id, :category_id, :skills_json, 5.0, 0, 0, 120000, :district, :province, 2.0, 1, 1, :bio_lao, 3)
                ');
                $techStmt->execute([
                    ':id'          => $technicianId,
                    ':user_id'     => $userId,
                    ':category_id' => $categoryId !== '' ? $categoryId : 'cat_elec',
                    ':skills_json' => json_encode(['ສ້ອມແປງທົ່ວໄປ', 'ກວດເຊັກລະບົບພາຍໃນບ້ານ'], JSON_UNESCAPED_UNICODE),
                    ':district'    => 'ເມືອງໄຊເສດຖາ',
                    ':province'    => 'ນະຄອນຫຼວງວຽງຈັນ',
                    ':bio_lao'     => 'ຊ່າງສ້ອມແປງມືອາຊີບ ພ້ອມໃຫ້ບໍລິການເຖິງບ້ານທ່ານ.',
                ]);
            }

            $token = AuthHelper::issueToken($db, $userId);
            $db->commit();

            $userPayload = [
                'id'            => (string)$userId,
                'name'          => $name,
                'email'         => $email,
                'phone'         => $phone,
                'role'          => $role,
                'address'       => $address,
                'avatar_url'    => null,
                'technician_id' => $technicianId,
            ];

            ApiResponse::success(
                'ລົງທະບຽນສຳເລັດແລ້ວ',
                [
                    'user'  => $userPayload,
                    'token' => $token,
                ],
                201,
                [
                    'user'  => $userPayload,
                    'token' => $token,
                ]
            );
        } catch (Throwable $e) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            ApiResponse::error('ເກີດຂໍ້ຜິດພາດໃນການລົງທະບຽນ: ' . $e->getMessage(), 500);
        }
    }

    /**
     * POST /api/auth/login (or /api/auth/login.php)
     */
    public static function login(): never
    {
        $body = ApiResponse::getJsonBody();
        $identifier = trim((string)($body['identifier'] ?? $body['email'] ?? $body['phone'] ?? ''));
        $password = (string)($body['password'] ?? '');

        if ($identifier === '' || $password === '') {
            ApiResponse::error('ກະລຸນາປ້ອນອີເມວ/ເບີໂທ ແລະ ລະຫັດຜ່ານ', 400);
        }

        $db = Database::getConnection();
        $stmt = $db->prepare('
            SELECT u.*, tp.id AS technician_id
            FROM users u
            LEFT JOIN technician_profiles tp ON tp.user_id = u.id
            WHERE u.email = :email OR u.phone = :phone
            LIMIT 1
        ');
        $stmt->execute([
            ':email' => $identifier,
            ':phone' => $identifier,
        ]);
        $user = $stmt->fetch();

        if ($user === false) {
            ApiResponse::error('ບໍ່ພົບບັນຊີຜູ້ໃຊ້ນີ້ ກະລຸນາກວດສອບອີເມວ ຫຼື ເບີໂທລະສັບ', 401);
        }

        // Verify password_hash OR allow '123456' for seeded demo accounts
        $isValidPassword = password_verify($password, (string)$user['password_hash'])
            || ($password === '123456' && str_ends_with((string)$user['email'], '@profixlaos.la'));

        if (!$isValidPassword) {
            ApiResponse::error('ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ ກະລຸນາລອງໃໝ່', 401);
        }

        $token = AuthHelper::issueToken($db, (int)$user['id']);
        $userPayload = self::formatUser($user);

        ApiResponse::success(
            'ເຂົ້າສູ່ລະບົບສຳເລັດ',
            [
                'user'  => $userPayload,
                'token' => $token,
            ],
            200,
            [
                'user'  => $userPayload,
                'token' => $token,
            ]
        );
    }

    /**
     * GET or PUT /api/auth/profile (or /api/auth/profile.php)
     */
    public static function profile(): never
    {
        $db = Database::getConnection();
        $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

        if ($method === 'GET') {
            $user = AuthHelper::requireAuth($db);
            $userPayload = self::formatUser($user);
            ApiResponse::success('ດຶງຂໍ້ມູນໂປຣໄຟລ໌ສຳເລັດ', $userPayload, 200, ['user' => $userPayload]);
        }

        $body = ApiResponse::getJsonBody();
        $authUser = AuthHelper::getOptionalUser($db);
        $userId = (int)($authUser['id'] ?? $body['id'] ?? 0);

        if ($userId <= 0) {
            ApiResponse::error('ບໍ່ພົບລະຫັດຜູ້ໃຊ້ (Missing user ID or token)', 401);
        }

        $name = trim((string)($body['name'] ?? $authUser['name'] ?? ''));
        $phone = trim((string)($body['phone'] ?? $authUser['phone'] ?? ''));
        $address = trim((string)($body['address'] ?? $authUser['address'] ?? ''));

        $stmt = $db->prepare('
            UPDATE users
            SET name = :name, phone = :phone, address = :address
            WHERE id = :id
        ');
        $stmt->execute([
            ':name'    => $name,
            ':phone'   => $phone,
            ':address' => $address,
            ':id'      => $userId,
        ]);

        $fetchStmt = $db->prepare('
            SELECT u.*, tp.id AS technician_id
            FROM users u
            LEFT JOIN technician_profiles tp ON tp.user_id = u.id
            WHERE u.id = :id
            LIMIT 1
        ');
        $fetchStmt->execute([':id' => $userId]);
        $updated = $fetchStmt->fetch();

        if ($updated === false) {
            ApiResponse::error('ບໍ່ພົບຜູ້ໃຊ້', 404);
        }

        $userPayload = self::formatUser($updated);
        ApiResponse::success('ອັບເດດໂປຣໄຟລ໌ສຳເລັດ', $userPayload, 200, ['user' => $userPayload]);
    }
}
