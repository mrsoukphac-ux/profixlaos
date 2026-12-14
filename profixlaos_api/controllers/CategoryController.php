<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/response.php';

class CategoryController
{
    /**
     * GET /api/categories (or /api/categories/list.php)
     */
    public static function list(): never
    {
        $db = Database::getConnection();
        $stmt = $db->query('
            SELECT id, name_lao, name_en, description_lao, icon_name, color_hex
            FROM service_categories
            ORDER BY sort_order ASC, id ASC
        ');
        $rows = $stmt->fetchAll();

        $categories = array_map(static function (array $row): array {
            return [
                'id'              => (string)$row['id'],
                'name_lao'        => (string)$row['name_lao'],
                'name_en'         => (string)$row['name_en'],
                'description_lao' => (string)$row['description_lao'],
                'icon_name'       => (string)$row['icon_name'],
                'color_hex'       => (int)$row['color_hex'],
            ];
        }, $rows);

        ApiResponse::success(
            'ດຶງຂໍ້ມູນໝວດໝູ່ຊ່າງສຳເລັດ',
            $categories,
            200,
            ['categories' => $categories]
        );
    }
}
