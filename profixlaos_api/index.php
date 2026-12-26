<?php
declare(strict_types=1);

/**
 * ProfixLaos REST API Front Controller & Router
 * Supports both clean REST routes (e.g. POST /api/auth/login, PATCH /api/bookings/{id}/status)
 * and direct script endpoints (e.g. /api/auth/login.php).
 */

require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . '/helpers/response.php';
require_once __DIR__ . '/controllers/AuthController.php';
require_once __DIR__ . '/controllers/CategoryController.php';
require_once __DIR__ . '/controllers/TechnicianController.php';
require_once __DIR__ . '/controllers/BookingController.php';

$requestUri = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');

// Serve Swagger UI or swagger.json if requested via front controller
if (str_ends_with($requestUri, '/public/docs.php') || str_ends_with($requestUri, '/docs')) {
    require __DIR__ . '/public/docs.php';
    exit;
}
if (str_ends_with($requestUri, '/public/swagger.json') || str_ends_with($requestUri, '/swagger.json')) {
    header('Access-Control-Allow-Origin: *');
    header('Content-Type: application/json; charset=UTF-8');
    readfile(__DIR__ . '/public/swagger.json');
    exit;
}

applyCorsHeaders();

// Normalize path relative to '/api'
$path = $requestUri;
if (($apiPos = strpos($path, '/api')) !== false) {
    $path = substr($path, $apiPos);
}
$path = rtrim($path, '/');
if ($path === '') {
    $path = '/';
}

// Health check / Root endpoint
if ($path === '/' || $path === '/api' || $path === '/index.php') {
    ApiResponse::success('ProfixLaos REST API is running', [
        'name'         => 'ProfixLaos REST API',
        'version'      => '1.0.0',
        'database'     => 'papayashot_technic',
        'docs_url'     => '/profixlaos_api/public/docs.php',
        'swagger_json' => '/profixlaos_api/public/swagger.json',
    ]);
}

// ----------------------------------------------------------------------------
// 1. Auth Routes
// ----------------------------------------------------------------------------
if (($path === '/api/auth/register' || $path === '/api/auth/register.php') && $method === 'POST') {
    AuthController::register();
}
if (($path === '/api/auth/login' || $path === '/api/auth/login.php') && $method === 'POST') {
    AuthController::login();
}
if ($path === '/api/auth/profile' || $path === '/api/auth/profile.php') {
    AuthController::profile();
}

// ----------------------------------------------------------------------------
// 2. Categories Routes
// ----------------------------------------------------------------------------
if (($path === '/api/categories' || $path === '/api/categories/list.php') && $method === 'GET') {
    CategoryController::list();
}

// ----------------------------------------------------------------------------
// 3. Technicians Routes
// ----------------------------------------------------------------------------
if (($path === '/api/technicians' || $path === '/api/technicians/list.php') && $method === 'GET') {
    TechnicianController::list();
}
if (
    ($path === '/api/technicians/availability' || $path === '/api/technicians/availability.php')
    && in_array($method, ['PUT', 'PATCH', 'POST'], true)
) {
    TechnicianController::updateAvailability();
}
if ($path === '/api/technicians/detail.php') {
    if (in_array($method, ['PUT', 'PATCH', 'POST'], true)) {
        TechnicianController::updateProfile();
    } else {
        TechnicianController::detail();
    }
}
if (preg_match('#^/api/technicians/([^/]+)/availability$#', $path, $matches) && in_array($method, ['PUT', 'PATCH'], true)) {
    TechnicianController::updateAvailability($matches[1]);
}
if (preg_match('#^/api/technicians/([^/]+)$#', $path, $matches)) {
    if ($method === 'GET') {
        TechnicianController::detail($matches[1]);
    } elseif (in_array($method, ['PUT', 'PATCH'], true)) {
        TechnicianController::updateProfile($matches[1]);
    }
}

// ----------------------------------------------------------------------------
// 4. Bookings Routes
// ----------------------------------------------------------------------------
if (($path === '/api/bookings' || $path === '/api/bookings/list.php') && $method === 'GET') {
    BookingController::list();
}
if (($path === '/api/bookings' || $path === '/api/bookings/create.php') && $method === 'POST') {
    BookingController::create();
}
if (
    ($path === '/api/bookings/update_status.php' || $path === '/api/bookings/status')
    && in_array($method, ['PUT', 'PATCH', 'POST'], true)
) {
    BookingController::updateStatus();
}
if (
    preg_match('#^/api/bookings/([^/]+)/status$#', $path, $matches)
    && in_array($method, ['PATCH', 'PUT', 'POST'], true)
) {
    BookingController::updateStatus($matches[1]);
}
if (
    ($path === '/api/bookings/pay.php' || $path === '/api/bookings/pay')
    && in_array($method, ['PUT', 'PATCH', 'POST'], true)
) {
    BookingController::pay();
}
if (
    preg_match('#^/api/bookings/([^/]+)/pay$#', $path, $matches)
    && in_array($method, ['PATCH', 'PUT', 'POST'], true)
) {
    BookingController::pay($matches[1]);
}

ApiResponse::error("ບໍ່ພົບ Endpoint ທີ່ຮ້ອງຂໍ ($method $path)", 404);
