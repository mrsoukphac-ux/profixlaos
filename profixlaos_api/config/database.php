<?php
declare(strict_types=1);

/**
 * PDO Database Connection for ProfixLaos API
 * Reads credentials from environment variables or optional .env file,
 * falling back to safe hosting defaults (papayashot_technic @ localhost).
 */
class Database
{
    private static ?PDO $instance = null;

    public static function loadEnv(string $envPath): void
    {
        if (!is_file($envPath) || !is_readable($envPath)) {
            return;
        }
        $lines = file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        if ($lines === false) {
            return;
        }
        foreach ($lines as $line) {
            $trimmed = trim($line);
            if ($trimmed === '' || str_starts_with($trimmed, '#')) {
                continue;
            }
            $parts = explode('=', $trimmed, 2);
            if (count($parts) === 2) {
                $key = trim($parts[0]);
                $val = trim($parts[1], " \t\n\r\0\x0B\"'");
                if (getenv($key) === false) {
                    putenv("$key=$val");
                    $_ENV[$key] = $val;
                }
            }
        }
    }

    public static function getConnection(): PDO
    {
        if (self::$instance !== null) {
            return self::$instance;
        }

        self::loadEnv(dirname(__DIR__) . '/.env');

        $host = getenv('DB_HOST') ?: ($_ENV['DB_HOST'] ?? 'localhost');
        $port = getenv('DB_PORT') ?: ($_ENV['DB_PORT'] ?? '3306');
        $dbName = getenv('DB_DATABASE') ?: ($_ENV['DB_DATABASE'] ?? 'papayashot_technic');
        $username = getenv('DB_USERNAME') ?: ($_ENV['DB_USERNAME'] ?? 'papayashot_technic');
        $password = getenv('DB_PASSWORD');
        if ($password === false) {
            $password = $_ENV['DB_PASSWORD'] ?? '';
        }

        $dsn = sprintf(
            'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            $host,
            $port,
            $dbName
        );

        $options = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ];

        try {
            self::$instance = new PDO($dsn, (string)$username, (string)$password, $options);
            return self::$instance;
        } catch (PDOException $e) {
            http_response_code(500);
            header('Content-Type: application/json; charset=UTF-8');
            echo json_encode([
                'success' => false,
                'message' => 'ບໍ່ສາມາດເຊື່ອມຕໍ່ຖານຂໍ້ມູນ MySQL ໄດ້ (Database connection error)',
                'error'   => (getenv('APP_DEBUG') === 'true') ? $e->getMessage() : null,
            ], JSON_UNESCAPED_UNICODE);
            exit;
        }
    }
}
