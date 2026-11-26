<?php
header('Content-Type: application/json');
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

$routes = [
    '/health'      => ['status' => 'OK'],
    '/version'     => ['version' => getenv('APP_VERSION') ?: 'dev',
                       'commit'  => getenv('GIT_SHA') ?: 'unknown'],
    '/environment' => ['environment' => getenv('APP_ENV')],
];

if (isset($routes[$path])) {
    echo json_encode($routes[$path]);
} else {
    http_response_code(404);
    echo json_encode(['error' => 'not found']);
}
