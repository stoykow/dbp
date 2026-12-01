<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    header('Allow: GET');
    http_response_code(405);
    echo json_encode(['fehler' => 'Dieser Endpunkt unterstützt GET.']);
    exit;
}

$fundort = $_GET['fundort'] ?? '';
if (!is_string($fundort)) {
    http_response_code(400);
    echo json_encode(['fehler' => 'Bitte gib einen einzelnen Fundort an.']);
    exit;
}
$fundort = trim($fundort);

try {
    $pdo = require __DIR__ . '/../config/datenbank.php';

    if ($fundort === '') {
        $abfrage = $pdo->query(
            'SELECT id, gegenstand, fundort FROM fund ORDER BY id DESC'
        );
    } else {
        $abfrage = $pdo->prepare(
            'SELECT id, gegenstand, fundort FROM fund WHERE fundort = :fundort ORDER BY id DESC'
        );
        $abfrage->execute(['fundort' => $fundort]);
    }

    echo json_encode(['funde' => $abfrage->fetchAll()], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
} catch (PDOException | JsonException $fehler) {
    error_log($fehler->getMessage());
    http_response_code(503);
    echo json_encode(['fehler' => 'Die Fundliste ist vorübergehend nicht verfügbar.']);
}
