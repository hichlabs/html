<?php
/**
 * PNETLab PHP built-in server router
 * Routes requests for the Replit environment
 */

$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

// Serve static files directly
if ($uri !== '/' && file_exists(__DIR__ . $uri) && !is_dir(__DIR__ . $uri)) {
    return false; // Let PHP serve the file directly
}

// Route: root -> redirect to lab page
if ($uri === '/') {
    header('Location: /themes/default/index.html');
    exit;
}

// Route: serve index.html for theme paths
if (is_dir(__DIR__ . $uri)) {
    $index = rtrim($uri, '/') . '/index.html';
    if (file_exists(__DIR__ . $index)) {
        return false;
    }
}

// Route: API and store - try to include PHP files
$phpFile = __DIR__ . $uri . '.php';
if (file_exists($phpFile)) {
    include $phpFile;
    exit;
}

// Route: store/public paths that exist
$storePath = __DIR__ . '/store/public' . $uri;
if (file_exists($storePath) && !is_dir($storePath)) {
    // Serve the file
    $ext = pathinfo($storePath, PATHINFO_EXTENSION);
    $mimes = [
        'css' => 'text/css',
        'js'  => 'application/javascript',
        'png' => 'image/png',
        'jpg' => 'image/jpeg',
        'gif' => 'image/gif',
        'svg' => 'image/svg+xml',
        'ico' => 'image/x-icon',
        'ttf' => 'font/ttf',
        'woff' => 'font/woff',
        'woff2' => 'font/woff2',
    ];
    if (isset($mimes[$ext])) {
        header('Content-Type: ' . $mimes[$ext]);
    }
    readfile($storePath);
    exit;
}

// 404
http_response_code(404);
echo '<h2>404 - Not Found</h2><p>' . htmlspecialchars($uri) . '</p>';
