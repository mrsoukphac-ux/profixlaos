<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/response.php';

class BookingController
{
    /**
     * Format booking row to match Flutter BookingModel.fromJson
     */
    public static function formatBooking(array $row): array
    {
        return [
            'id'                  => (string)$row['id'],
            'customer_id'         => (string)$row['customer_id'],
            'customer_name'       => (string)$row['customer_name'],
            'customer_phone'      => (string)$row['customer_phone'],
            'technician_id'       => (string)$row['technician_id'],
            'technician_name'     => (string)$row['technician_name'],
            'technician_phone'    => (string)$row['technician_phone'],
            'category_name_lao'   => (string)$row['category_name_lao'],
            'problem_description' => (string)$row['problem_description'],
            'service_address'     => (string)$row['service_address'],
            'scheduled_date'      => (string)$row['scheduled_date'],
            'scheduled_time_slot' => (string)$row['scheduled_time_slot'],
            'estimated_price_kip' => (int)$row['estimated_price_kip'],
            'status'              => (string)$row['status'],
            'payment_method'      => (string)($row['payment_method'] ?? 'bank_qr'),
            'payment_status'      => (string)($row['payment_status'] ?? 'unpaid'),
            'payment_reference'   => $row['payment_reference'] ?? null,
            'paid_at'             => $row['paid_at'] ?? null,
            'created_at'          => (string)$row['created_at'],
            'technician_note'     => $row['technician_note'] ?? null,
        ];
    }

    /**
     * Normalize action/status values ('accept' -> 'accepted', 'on_the_way' -> 'on_the_way', etc.)
     */
    public static function normalizeStatus(string $rawStatus): ?string
    {
        $map = [
            'pending'     => 'pending',
            'accept'      => 'accepted',
            'accepted'    => 'accepted',
            'on_the_way'  => 'on_the_way',
            'ontheway'    => 'on_the_way',
            'reject'      => 'rejected',
            'rejected'    => 'rejected',
            'in_progress' => 'in_progress',
            'inprogress'  => 'in_progress',
            'complete'    => 'completed',
            'completed'   => 'completed',
            'cancel'      => 'cancelled',
            'cancelled'   => 'cancelled',
        ];
        $key = strtolower(trim($rawStatus));
        return $map[$key] ?? null;
    }

    /**
     * Normalize payment method values ('wallet' / 'e_wallet' -> 'wallet')
     */
    public static function normalizePaymentMethod(string $rawMethod): ?string
    {
        $map = [
            'cash'     => 'cash',
            'bank_qr'  => 'bank_qr',
            'qr'       => 'bank_qr',
            'bank'     => 'bank_qr',
            'wallet'   => 'wallet',
            'e_wallet' => 'wallet',
            'ewallet'  => 'wallet',
        ];
        $key = strtolower(trim($rawMethod));
        return $map[$key] ?? null;
    }

    /**
     * GET /api/bookings (or /api/bookings/list.php)
     * Supports filtering by customer_id, technician_id, status
     */
    public static function list(): never
    {
        $db = Database::getConnection();

        $customerId = trim((string)($_GET['customer_id'] ?? ''));
        $technicianId = trim((string)($_GET['technician_id'] ?? ''));
        $status = trim((string)($_GET['status'] ?? ''));

        $sql = 'SELECT * FROM bookings WHERE 1=1';
        $params = [];

        if ($customerId !== '') {
            // Handle Flutter demo id 'cust_01' -> 1 seamlessly
            $numericCustomerId = preg_replace('/\D+/', '', $customerId);
            $sql .= ' AND customer_id = :customer_id';
            $params[':customer_id'] = $numericCustomerId !== '' ? (int)$numericCustomerId : $customerId;
        }

        if ($technicianId !== '') {
            $sql .= ' AND technician_id = :technician_id';
            $params[':technician_id'] = $technicianId;
        }

        if ($status !== '') {
            $normalized = self::normalizeStatus($status);
            if ($normalized !== null) {
                $sql .= ' AND status = :status';
                $params[':status'] = $normalized;
            }
        }

        $sql .= ' ORDER BY created_at DESC, id DESC';

        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

        $bookings = array_map([self::class, 'formatBooking'], $rows);

        ApiResponse::success(
            'ດຶງຂໍ້ມູນລາຍການຈອງຊ່າງສຳເລັດ',
            $bookings,
            200,
            ['bookings' => $bookings]
        );
    }

    /**
     * POST /api/bookings (or /api/bookings/create.php)
     */
    public static function create(): never
    {
        $db = Database::getConnection();
        $body = ApiResponse::getJsonBody();

        $rawCustomerId = (string)($body['customer_id'] ?? '1');
        $numericCustomerId = (int)(preg_replace('/\D+/', '', $rawCustomerId) ?: 1);

        $customerName = trim((string)($body['customer_name'] ?? 'ລູກຄ້າ'));
        $customerPhone = trim((string)($body['customer_phone'] ?? ''));
        $technicianId = trim((string)($body['technician_id'] ?? ''));
        $technicianName = trim((string)($body['technician_name'] ?? ''));
        $technicianPhone = trim((string)($body['technician_phone'] ?? ''));
        $categoryNameLao = trim((string)($body['category_name_lao'] ?? 'ຊ່າງສ້ອມແປງ'));
        $problemDescription = trim((string)($body['problem_description'] ?? ''));
        $serviceAddress = trim((string)($body['service_address'] ?? ''));
        $rawDate = trim((string)($body['scheduled_date'] ?? date('Y-m-d')));
        $scheduledDate = substr($rawDate, 0, 10);
        $scheduledTimeSlot = trim((string)($body['scheduled_time_slot'] ?? '09:00 - 11:00'));
        $estimatedPriceKip = (int)($body['estimated_price_kip'] ?? 150000);
        $paymentMethod = self::normalizePaymentMethod((string)($body['payment_method'] ?? 'bank_qr')) ?? 'bank_qr';

        if ($technicianId === '' || $problemDescription === '' || $serviceAddress === '') {
            ApiResponse::error('ກະລຸນາປ້ອນຂໍ້ມູນການຈອງໃຫ້ຄົບຖ້ວນ (ຊ່າງ, ລາຍລະອຽດບັນຫາ ແລະ ສະຖານທີ່)', 400);
        }

        // Lookup technician details if name/phone not supplied
        if ($technicianName === '' || $technicianPhone === '') {
            $techStmt = $db->prepare('
                SELECT u.name, u.phone, sc.name_lao AS category_name_lao, tp.starting_price_kip
                FROM technician_profiles tp
                INNER JOIN users u ON u.id = tp.user_id
                INNER JOIN service_categories sc ON sc.id = tp.category_id
                WHERE tp.id = :id
                LIMIT 1
            ');
            $techStmt->execute([':id' => $technicianId]);
            $techRow = $techStmt->fetch();
            if ($techRow === false) {
                ApiResponse::error('ບໍ່ພົບຂໍ້ມູນຊ່າງທີ່ເລືອກ', 404);
            }
            $technicianName = (string)$techRow['name'];
            $technicianPhone = (string)$techRow['phone'];
            $categoryNameLao = (string)$techRow['category_name_lao'];
            if ($estimatedPriceKip <= 0) {
                $estimatedPriceKip = (int)$techRow['starting_price_kip'];
            }
        }

        // Generate readable Booking ID e.g. BK-2026-005
        $countStmt = $db->query('SELECT COUNT(*) FROM bookings');
        $nextNum = ((int)$countStmt->fetchColumn()) + 1;
        $bookingId = sprintf('BK-%s-%03d', date('Y'), $nextNum);

        // Ensure uniqueness if rows were deleted
        $checkIdStmt = $db->prepare('SELECT id FROM bookings WHERE id = :id');
        $checkIdStmt->execute([':id' => $bookingId]);
        if ($checkIdStmt->fetch() !== false) {
            $bookingId = sprintf('BK-%s-%03d-%s', date('Y'), $nextNum, substr( uniqid(), -3));
        }

        $stmt = $db->prepare('
            INSERT INTO bookings (
                id, customer_id, customer_name, customer_phone,
                technician_id, technician_name, technician_phone,
                category_name_lao, problem_description, service_address,
                scheduled_date, scheduled_time_slot, estimated_price_kip, status, payment_method
            ) VALUES (
                :id, :customer_id, :customer_name, :customer_phone,
                :technician_id, :technician_name, :technician_phone,
                :category_name_lao, :problem_description, :service_address,
                :scheduled_date, :scheduled_time_slot, :estimated_price_kip, :status, :payment_method
            )
        ');
        $stmt->execute([
            ':id'                  => $bookingId,
            ':customer_id'         => $numericCustomerId,
            ':customer_name'       => $customerName,
            ':customer_phone'      => $customerPhone,
            ':technician_id'       => $technicianId,
            ':technician_name'     => $technicianName,
            ':technician_phone'    => $technicianPhone,
            ':category_name_lao'   => $categoryNameLao,
            ':problem_description' => $problemDescription,
            ':service_address'     => $serviceAddress,
            ':scheduled_date'      => $scheduledDate,
            ':scheduled_time_slot' => $scheduledTimeSlot,
            ':estimated_price_kip' => $estimatedPriceKip,
            ':status'              => 'pending',
            ':payment_method'      => $paymentMethod,
        ]);

        $fetchStmt = $db->prepare('SELECT * FROM bookings WHERE id = :id LIMIT 1');
        $fetchStmt->execute([':id' => $bookingId]);
        $created = self::formatBooking($fetchStmt->fetch());

        ApiResponse::success(
            'ສ້າງລາຍການຈອງຊ່າງສຳເລັດແລ້ວ',
            $created,
            201,
            ['booking' => $created]
        );
    }

    /**
     * PATCH / PUT /api/bookings/{id}/status (or /api/bookings/update_status.php)
     */
    public static function updateStatus(?string $id = null): never
    {
        $db = Database::getConnection();
        $body = ApiResponse::getJsonBody();

        $bookingId = trim((string)($id ?? $body['booking_id'] ?? $body['id'] ?? ''));
        $rawStatus = trim((string)($body['status'] ?? ''));
        $technicianNote = isset($body['technician_note']) ? trim((string)$body['technician_note']) : null;

        if ($bookingId === '' || $rawStatus === '') {
            ApiResponse::error('ກະລຸນາລະບຸລະຫັດການຈອງ (booking_id) ແລະ ສະຖານະໃໝ່ (status)', 400);
        }

        $normalizedStatus = self::normalizeStatus($rawStatus);
        if ($normalizedStatus === null) {
            ApiResponse::error(
                'ຄ່າສະຖານະບໍ່ຖືກຕ້ອງ (ຮອງຮັບ: pending, accepted, on_the_way, in_progress, completed, rejected, cancelled)',
                400
            );
        }

        $checkStmt = $db->prepare('SELECT * FROM bookings WHERE id = :id LIMIT 1');
        $checkStmt->execute([':id' => $bookingId]);
        $existing = $checkStmt->fetch();

        if ($existing === false) {
            ApiResponse::error('ບໍ່ພົບລາຍການຈອງລະຫັດ: ' . $bookingId, 404);
        }

        $updateStmt = $db->prepare('
            UPDATE bookings
            SET
                status = :status,
                technician_note = COALESCE(:note, technician_note)
            WHERE id = :id
        ');
        $updateStmt->execute([
            ':status' => $normalizedStatus,
            ':note'   => $technicianNote,
            ':id'     => $bookingId,
        ]);

        // If marked completed, increment technician's completed_jobs counter
        if ($normalizedStatus === 'completed' && $existing['status'] !== 'completed') {
            $incStmt = $db->prepare('
                UPDATE technician_profiles
                SET completed_jobs = completed_jobs + 1
                WHERE id = :tech_id
            ');
            $incStmt->execute([':tech_id' => $existing['technician_id']]);
        }

        $checkStmt->execute([':id' => $bookingId]);
        $updated = self::formatBooking($checkStmt->fetch());

        ApiResponse::success(
            'ອັບເດດສະຖານະການຈອງສຳເລັດ',
            $updated,
            200,
            ['booking' => $updated]
        );
    }

    /**
     * PUT / PATCH / POST /api/bookings/{id}/pay (or /api/bookings/pay.php)
     */
    public static function pay(?string $id = null): never
    {
        $db = Database::getConnection();
        $body = ApiResponse::getJsonBody();

        $bookingId = trim((string)($id ?? $body['booking_id'] ?? $body['id'] ?? ''));
        if ($bookingId === '') {
            ApiResponse::error('ກະລຸນາລະບຸລະຫັດການຈອງ (booking_id)', 400);
        }

        $rawMethod = trim((string)($body['payment_method'] ?? 'bank_qr'));
        $paymentMethod = self::normalizePaymentMethod($rawMethod);
        if ($paymentMethod === null) {
            ApiResponse::error('ຊ່ອງທາງການຊຳລະເງິນບໍ່ຖືກຕ້ອງ (ຮອງຮັບ: cash, bank_qr, wallet)', 400);
        }

        $checkStmt = $db->prepare('SELECT * FROM bookings WHERE id = :id LIMIT 1');
        $checkStmt->execute([':id' => $bookingId]);
        $existing = $checkStmt->fetch();

        if ($existing === false) {
            ApiResponse::error('ບໍ່ພົບລາຍການຈອງລະຫັດ: ' . $bookingId, 404);
        }

        $referenceCode = trim((string)($body['payment_reference'] ?? ''));
        if ($referenceCode === '') {
            $referenceCode = 'PAY-' . date('YmdHis') . '-' . substr(bin2hex(random_bytes(2)), 0, 4);
        }

        $db->beginTransaction();
        try {
            $updateStmt = $db->prepare("
                UPDATE bookings
                SET
                    payment_method = :payment_method,
                    payment_status = 'paid',
                    payment_reference = :payment_reference,
                    paid_at = NOW()
                WHERE id = :id
            ");
            $updateStmt->execute([
                ':payment_method'    => $paymentMethod,
                ':payment_reference' => $referenceCode,
                ':id'                => $bookingId,
            ]);

            $payStmt = $db->prepare("
                INSERT INTO payments (reference_code, booking_id, customer_name, technician_name, amount_kip, payment_method, status)
                VALUES (:reference_code, :booking_id, :customer_name, :technician_name, :amount_kip, :payment_method, 'confirmed')
                ON DUPLICATE KEY UPDATE
                    payment_method = VALUES(payment_method),
                    status = 'confirmed',
                    paid_at = CURRENT_TIMESTAMP
            ");
            $payStmt->execute([
                ':reference_code'  => $referenceCode,
                ':booking_id'      => $bookingId,
                ':customer_name'   => (string)$existing['customer_name'],
                ':technician_name' => (string)$existing['technician_name'],
                ':amount_kip'      => (int)$existing['estimated_price_kip'],
                ':payment_method'  => $paymentMethod,
            ]);

            $db->commit();
        } catch (Throwable $e) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            ApiResponse::error('ເກີດຂໍ້ຜິດພາດໃນການບັນທຶກການຊຳລະເງິນ: ' . $e->getMessage(), 500);
        }

        $checkStmt->execute([':id' => $bookingId]);
        $updated = self::formatBooking($checkStmt->fetch());

        ApiResponse::success(
            'ບັນທຶກການຊຳລະເງິນສຳເລັດ',
            $updated,
            200,
            ['booking' => $updated]
        );
    }
}
