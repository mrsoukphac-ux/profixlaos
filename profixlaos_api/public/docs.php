<?php
declare(strict_types=1);
header('Content-Type: text/html; charset=UTF-8');
?>
<!DOCTYPE html>
<html lang="lo">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ProfixLaos REST API - Swagger UI Documentation</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui.css" />
  <style>
    body {
      margin: 0;
      background: #f5f7fa;
      font-family: "Phetsarath OT", "Noto Sans Lao", -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    }
    .profix-banner {
      background: linear-gradient(135deg, #0D47A1, #1976D2);
      color: #fff;
      padding: 16px 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      box-shadow: 0 2px 8px rgba(0,0,0,0.12);
    }
    .profix-banner h1 {
      margin: 0;
      font-size: 20px;
    }
    .profix-banner p {
      margin: 4px 0 0;
      font-size: 13px;
      opacity: 0.9;
    }
    .profix-badge {
      background: rgba(255,255,255,0.18);
      padding: 6px 12px;
      border-radius: 20px;
      font-size: 12px;
      font-weight: 600;
    }
  </style>
</head>
<body>
  <div class="profix-banner">
    <div>
      <h1>ProfixLaos REST API Documentation</h1>
      <p>ແອັບຄົ້ນຫາຊ່າງ ແລະ ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ (Database: papayashot_technic)</p>
    </div>
    <div class="profix-badge">OpenAPI 3.0 • PHP 8+ &amp; MySQL</div>
  </div>

  <div id="swagger-ui"></div>

  <script src="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui-bundle.js"></script>
  <script>
    window.onload = function() {
      window.ui = SwaggerUIBundle({
        url: "./swagger.json",
        dom_id: '#swagger-ui',
        deepLinking: true,
        docExpansion: "list",
        defaultModelsExpandDepth: 1,
        persistAuthorization: true
      });
    };
  </script>
</body>
</html>
