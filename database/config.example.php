<?php
/**
 * 数据库配置文件示例
 * 使用前请复制为 config.php 并修改相应配置
 */

// 数据库连接配置
define('DB_HOST', 'localhost');      // 数据库主机
define('DB_NAME', 'dunhuang_culture'); // 数据库名称
define('DB_USER', 'root');            // 数据库用户名
define('DB_PASS', '');                // 数据库密码
define('DB_CHARSET', 'utf8mb4');      // 字符集
define('DB_PORT', 3306);              // 端口

// PDO连接方式
function getDBConnection() {
    try {
        $dsn = "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=" . DB_CHARSET . ";port=" . DB_PORT;
        $options = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ];
        $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
        return $pdo;
    } catch (PDOException $e) {
        die("数据库连接失败: " . $e->getMessage());
    }
}

// MySQLi连接方式
function getMySQLiConnection() {
    $conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME, DB_PORT);
    
    if ($conn->connect_error) {
        die("数据库连接失败: " . $conn->connect_error);
    }
    
    $conn->set_charset(DB_CHARSET);
    return $conn;
}

// 测试连接
function testConnection() {
    try {
        $pdo = getDBConnection();
        echo "数据库连接成功!\n";
        return true;
    } catch (Exception $e) {
        echo "数据库连接失败: " . $e->getMessage() . "\n";
        return false;
    }
}

// 如果直接运行此文件，测试连接
if (basename(__FILE__) == basename($_SERVER['PHP_SELF'])) {
    testConnection();
}
?>
