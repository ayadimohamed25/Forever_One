<?php
// Prints what one GET API call returns for the demo company, for the web
// screenshots (tool/web_screens_test.dart). Command line only, read only: it
// runs the backend's own controller on the local database, as the demo
// company's administrator, without signing in.
//
//   php tool/fetch_fixture.php <backend dir> <path, e.g. /sales> [query]
//   FIXTURE_EMAIL=stock@elbaraka.tn php tool/fetch_fixture.php ...   (as that user)
if (PHP_SAPI !== 'cli') exit(1);

[$_, $backend, $path] = $argv;
parse_str($argv[3] ?? '', $_GET);
$_SERVER['REQUEST_METHOD'] = 'GET';

require "$backend/vendor/autoload.php";
Dotenv\Dotenv::createImmutable($backend)->load();

// The route table, without dispatching a request.
$router = new class {
    public array $get = [];
    public function get(string $p, array $h): void { $this->get[$p] = $h; }
    public function post(string $p, array $h): void {}
};
require "$backend/src/routes.php";

$handler = $router->get["$base$path"] ?? null;
if (!$handler) {
    fwrite(STDERR, "no GET route for $path\n");
    exit(2);
}

// As the company's administrator, or as the user whose email is in
// FIXTURE_EMAIL (the role screenshots: stock@elbaraka.tn, ventes@elbaraka.tn).
$email = getenv('FIXTURE_EMAIL') ?: null;
$stmt = App\Config\Database::connect()->prepare(
    "SELECT u.id, u.tenant_id, u.role FROM users u JOIN tenants t ON t.id = u.tenant_id
     WHERE t.name = ? AND u.is_active = 1 AND " . ($email ? 'u.email = ?' : "u.role = 'admin'") . "
     ORDER BY u.email LIMIT 1"
);
$stmt->execute($email ? ['Épicerie El Baraka', $email] : ['Épicerie El Baraka']);
$admin = $stmt->fetch(PDO::FETCH_ASSOC);
$GLOBALS['claims'] = [
    'user_id' => $admin['id'],
    'tenant_id' => $admin['tenant_id'],
    'role' => $admin['role'],
];

[$class, $method] = $handler;
$controller = eval("return new class extends \\$class {
    protected function authenticate(): array { return \$GLOBALS['claims']; }
};");
$controller->$method();
