<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/response.php';

class TechnicianController
{
    /**
     * Format technician database row + reviews to match Flutter TechnicianModel.fromJson
     */
    public static function formatTechnician(array $row, array $reviews = []): array
    {
        $skills = [];
        if (!empty($row['skills_json'])) {
            $decoded = json_decode((string)$row['skills_json'], true);
            if (is_array($decoded)) {
                $skills = array_values(array_map('strval', $decoded));
            }
        }

        return [
            'id'                 => (string)$row['id'],
            'user_id'            => (string)$row['user_id'],
            'name'               => (string)$row['name'],
            'phone'              => (string)$row['phone'],
            'category_id'        => (string)$row['category_id'],
            'category_name_lao'  => (string)$row['category_name_lao'],
            'skills'             => $skills,
            'rating'             => (float)$row['rating'],
            'review_count'       => (int)$row['review_count'],
            'completed_jobs'     => (int)$row['completed_jobs'],
            'starting_price_kip' => (int)$row['starting_price_kip'],
            'district'           => (string)$row['district'],
            'province'           => (string)$row['province'],
            'distance_km'        => (float)$row['distance_km'],
            'is_available'       => (int)$row['is_available'] === 1,
            'is_verified'        => (int)$row['is_verified'] === 1,
            'bio_lao'            => (string)$row['bio_lao'],
            'experience_years'   => (int)$row['experience_years'],
            'reviews'            => $reviews,
        ];
    }

    /**
     * Load reviews grouped by technician_id
     */
    private static function fetchReviewsByTechIds(PDO $db, array $techIds): array
    {
        if (empty($techIds)) {
            return [];
        }
        $placeholders = implode(',', array_fill(0, count($techIds), '?'));
        $stmt = $db->prepare("
            SELECT id, technician_id, customer_name, rating, comment, date_text
            FROM technician_reviews
            WHERE technician_id IN ($placeholders)
            ORDER BY id DESC
        ");
        $stmt->execute(array_values($techIds));
        $grouped = [];
        foreach ($stmt->fetchAll() as $rev) {
            $tid = (string)$rev['technician_id'];
            $grouped[$tid][] = [
                'id'            => (string)$rev['id'],
                'customer_name' => (string)$rev['customer_name'],
                'rating'        => (float)$rev['rating'],
                'comment'       => (string)$rev['comment'],
                'date_text'     => (string)$rev['date_text'],
            ];
        }
        return $grouped;
    }

    /**
     * GET /api/technicians (or /api/technicians/list.php)
     * Supports query filters: category_id, q (search), available
     */
    public static function list(): never
    {
        $db = Database::getConnection();

        $categoryId = trim((string)($_GET['category_id'] ?? ''));
        $search = trim((string)($_GET['q'] ?? $_GET['search'] ?? ''));
        $available = trim((string)($_GET['available'] ?? ''));

        $sql = '
            SELECT
                tp.*,
                u.name,
                u.phone,
                sc.name_lao AS category_name_lao
            FROM technician_profiles tp
            INNER JOIN users u ON u.id = tp.user_id
            INNER JOIN service_categories sc ON sc.id = tp.category_id
            WHERE 1=1
        ';
        $params = [];

        if ($categoryId !== '') {
            $sql .= ' AND tp.category_id = :category_id';
            $params[':category_id'] = $categoryId;
        }

        if ($available === '1' || strtolower($available) === 'true') {
            $sql .= ' AND tp.is_available = 1';
        }

        if ($search !== '') {
            $sql .= ' AND (
                u.name LIKE :q1
                OR sc.name_lao LIKE :q2
                OR tp.district LIKE :q3
                OR tp.skills_json LIKE :q4
            )';
            $like = '%' . $search . '%';
            $params[':q1'] = $like;
            $params[':q2'] = $like;
            $params[':q3'] = $like;
            $params[':q4'] = $like;
        }

        $sql .= ' ORDER BY tp.is_available DESC, tp.rating DESC, tp.completed_jobs DESC';

        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

        $techIds = array_column($rows, 'id');
        $reviewsMap = self::fetchReviewsByTechIds($db, $techIds);

        $technicians = array_map(static function (array $row) use ($reviewsMap): array {
            $tid = (string)$row['id'];
            return self::formatTechnician($row, $reviewsMap[$tid] ?? []);
        }, $rows);

        ApiResponse::success(
            'ດຶງຂໍ້ມູນລາຍຊື່ຊ່າງສຳເລັດ',
            $technicians,
            200,
            ['technicians' => $technicians]
        );
    }

    /**
     * GET /api/technicians/{id} (or /api/technicians/detail.php?id=tech_01)
     */
    public static function detail(?string $id = null): never
    {
        $db = Database::getConnection();
        $techId = trim((string)($id ?? $_GET['id'] ?? ''));

        if ($techId === '') {
            ApiResponse::error('ກະລຸນາລະບຸລະຫັດຊ່າງ (technician id)', 400);
        }

        $stmt = $db->prepare('
            SELECT
                tp.*,
                u.name,
                u.phone,
                sc.name_lao AS category_name_lao
            FROM technician_profiles tp
            INNER JOIN users u ON u.id = tp.user_id
            INNER JOIN service_categories sc ON sc.id = tp.category_id
            WHERE tp.id = :id
            LIMIT 1
        ');
        $stmt->execute([':id' => $techId]);
        $row = $stmt->fetch();

        if ($row === false) {
            ApiResponse::error('ບໍ່ພົບຂໍ້ມູນຊ່າງລະຫັດ: ' . $techId, 404);
        }

        $reviewsMap = self::fetchReviewsByTechIds($db, [$techId]);
        $technician = self::formatTechnician($row, $reviewsMap[$techId] ?? []);

        ApiResponse::success(
            'ດຶງຂໍ້ມູນຊ່າງສຳເລັດ',
            $technician,
            200,
            ['technician' => $technician]
        );
    }

    /**
     * PUT/PATCH /api/technicians/availability (or /api/technicians/availability.php)
     */
    public static function updateAvailability(?string $id = null): never
    {
        $db = Database::getConnection();
        $body = ApiResponse::getJsonBody();

        $techId = trim((string)($id ?? $body['technician_id'] ?? $body['id'] ?? ''));
        if ($techId === '') {
            ApiResponse::error('ກະລຸນາລະບຸ technician_id', 400);
        }

        $isAvailable = !empty($body['is_available']) && $body['is_available'] !== '0' ? 1 : 0;

        $stmt = $db->prepare('UPDATE technician_profiles SET is_available = :avail WHERE id = :id');
        $stmt->execute([
            ':avail' => $isAvailable,
            ':id'    => $techId,
        ]);

        self::detail($techId);
    }

    /**
     * PUT /api/technicians/{id} (or /api/technicians/detail.php)
     */
    public static function updateProfile(?string $id = null): never
    {
        $db = Database::getConnection();
        $body = ApiResponse::getJsonBody();
        $techId = trim((string)($id ?? $body['id'] ?? $body['technician_id'] ?? ''));

        if ($techId === '') {
            ApiResponse::error('ກະລຸນາລະບຸລະຫັດຊ່າງ (technician id)', 400);
        }

        $skills = $body['skills'] ?? ['ສ້ອມແປງທົ່ວໄປ'];
        $skillsJson = is_array($skills)
            ? json_encode($skills, JSON_UNESCAPED_UNICODE)
            : (string)$skills;

        $stmt = $db->prepare('
            UPDATE technician_profiles
            SET
                starting_price_kip = COALESCE(:price, starting_price_kip),
                district = COALESCE(:district, district),
                province = COALESCE(:province, province),
                bio_lao = COALESCE(:bio, bio_lao),
                experience_years = COALESCE(:exp, experience_years),
                skills_json = :skills
            WHERE id = :id
        ');
        $stmt->execute([
            ':price'    => isset($body['starting_price_kip']) ? (int)$body['starting_price_kip'] : null,
            ':district' => $body['district'] ?? null,
            ':province' => $body['province'] ?? null,
            ':bio'      => $body['bio_lao'] ?? null,
            ':exp'      => isset($body['experience_years']) ? (int)$body['experience_years'] : null,
            ':skills'   => $skillsJson,
            ':id'       => $techId,
        ]);

        self::detail($techId);
    }
}
