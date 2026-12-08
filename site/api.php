<?php
// ============================================================
// mannixbros.com API: the server side of every app, in one file.
//
// It uses mannixbros.com's OWN MySQL database, never davenn.com's. The
// login lives in .env beside this file on the server only (never in git):
//
//   DB_HOST=localhost
//   DB_NAME=...
//   DB_USER=...
//   DB_PASS=...
//
// .htaccess keeps .env (and every other hidden file) off the web.
//
// Shape, as on davenn.com: tables are created in the block below, and each
// endpoint is a guard clause at column 0 that echoes JSON and exits:
//   if ($method === 'GET' && $action === 'tips_list') { ... exit; }
// Every app's tables and actions start with that app's prefix (tips_ ...).
// ============================================================

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: https://mannixbros.com');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

// ── LOAD .env ──────────────────────────────────────────────────────────────
$env_file = __DIR__ . '/.env';
if (file_exists($env_file)) {
    foreach (file($env_file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
        $line = trim($line);
        if ($line === '' || $line[0] === '#' || !str_contains($line, '=')) continue;
        [$k, $v] = explode('=', $line, 2);
        $_ENV[trim($k)] = trim($v);
    }
}

function fail(int $code, string $message): void {
    http_response_code($code);
    echo json_encode(['error' => $message]);
    exit;
}

// ── DATABASE ───────────────────────────────────────────────────────────────
// No .env yet means the owner hasn't set the database up: say so plainly,
// and never echo connection details, which would name the server and user.
if (empty($_ENV['DB_NAME']) || empty($_ENV['DB_USER'])) {
    fail(503, 'The database is not set up yet.');
}
try {
    $pdo = new PDO(
        'mysql:host=' . ($_ENV['DB_HOST'] ?? 'localhost') . ';dbname=' . $_ENV['DB_NAME'] . ';charset=utf8mb4',
        $_ENV['DB_USER'],
        $_ENV['DB_PASS'] ?? '',
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
    );
} catch (PDOException $e) {
    error_log('mannixbros api: database connection failed: ' . $e->getMessage());
    fail(503, 'The database is not reachable right now.');
}

// ── CREATE TABLES ──────────────────────────────────────────────────────────
// Every request runs this block, so a new table appears on first use. Add
// each app's tables here, named with the app's prefix. Changing a column on
// a table that already exists needs a manual ALTER: this will not do it.

// ── REQUEST ────────────────────────────────────────────────────────────────
$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$body   = json_decode(file_get_contents('php://input') ?: 'null', true) ?? [];

// Health check: answers only once the database connection works, so opening
// https://mannixbros.com/api.php?action=ping shows the setup is finished.
if ($method === 'GET' && $action === 'ping') {
    $pdo->query('SELECT 1');
    echo json_encode(['ok' => true]);
    exit;
}

// ── APP ENDPOINTS ──────────────────────────────────────────────────────────
// Add each app's endpoints here, grouped by app.

fail(404, 'Unknown action.');
