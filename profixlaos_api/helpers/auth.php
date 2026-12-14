<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/response.php';

/**
 * Token & Password Authentication Helper
 */
class AuthHelper
{
    /**
     * Extract Bearer token from Authorization header
     */
    public static function getBearerToken(): ?string
    {
        $headers = [];
        if (function_exists('getallheaders')) {
            $headers = getallheaders();
        }
        $authHeader = $headers['Authorization']
            ?? $headers['authorization']
            ?? $_SERVER['HTTP_AUTHORIZATION']
            ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
            ?? null;

        if ($authHeader !== null && preg_match('/Bearer\s+(\S+)/i', (string)$authHeader, $matches)) {
            return $matches[1];
        }
        return null;
    }

    /**
     * Generate a secure random token and store it for the user
     */
    public static function issueToken(PDO $db, int $userId): string
    {
        $token = bin2hex(random_bytes(32));
        $stmt = $db->prepare('UPDATE users SET api_token = :token WHERE id = :id');
        $stmt->execute([
            ':token' => $token,
            ':id'    => $userId,
        ]);
        return $token;
    }

    /**
     * Retrieve the currently authenticated user if a valid Bearer token is provided
     */
    public static function getOptionalUser(PDO $db): ?array
    {
        $token = self::getBearerToken();
        if ($token === null || $token === '') {
            return null;
        }

        $stmt = $db->prepare('
            SELECT u.*, tp.id AS technician_id
            FROM users u
            LEFT JOIN technician_profiles tp ON tp.user_id = u.id
            WHERE u.api_token = :token
            LIMIT 1
        ');
        $stmt->execute([':token' => $token]);
        $user = $stmt->fetch();

        return $user !== false ? $user : null;
    }

    /**
     * Require a valid Bearer token or return HTTP 401 Unauthorized
     */
    public static function requireAuth(PDO $db): array
    {
        $user = self::getOptionalUser($db);
        if ($user === null) {
            ApiResponse::error('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນໃຊ້ງານ (Unauthorized)', 401);
        }
        return $user;
    }
}
