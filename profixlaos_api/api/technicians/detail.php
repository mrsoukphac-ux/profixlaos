<?php
declare(strict_types=1);

require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../controllers/TechnicianController.php';

applyCorsHeaders();
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($method === 'PUT' || $method === 'PATCH' || $method === 'POST') {
    TechnicianController::updateProfile();
} else {
    TechnicianController::detail();
}
