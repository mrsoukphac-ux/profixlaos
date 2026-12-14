<?php
declare(strict_types=1);

/**
 * Unified JSON Response Helper for ProfixLaos REST API
 * Returns consistent envelope: {"success": bool, "message": string, "data": ...}
 * plus top-level convenience keys so the Flutter app can read response['data'],
 * response['user'], response['categories'], response['technicians'], or response['bookings'].
 */
class ApiResponse
{
    public static function send(
        bool $success,
        string $message,
        mixed $data = null,
        int $statusCode = 200,
        array $extraRootKeys = []
    ): never {
        http_response_code($statusCode);
        header('Content-Type: application/json; charset=UTF-8');

        $payload = array_merge([
            'success' => $success,
            'message' => $message,
            'data'    => $data,
        ], $extraRootKeys);

        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        exit;
    }

    public static function success(
        string $message,
        mixed $data = null,
        int $statusCode = 200,
        array $extraRootKeys = []
    ): never {
        self::send(true, $message, $data, $statusCode, $extraRootKeys);
    }

    public static function error(
        string $message,
        int $statusCode = 400,
        mixed $data = null
    ): never {
        self::send(false, $message, $data, $statusCode);
    }

    /**
     * Parse JSON request body or form POST parameters safely
     */
    public static function getJsonBody(): array
    {
        $raw = file_get_contents('php://input');
        if ($raw !== false && trim($raw) !== '') {
            $decoded = json_decode($raw, true);
            if (is_array($decoded)) {
                return $decoded;
            }
        }
        return !empty($_POST) ? $_POST : [];
    }
}
