-- ========================================
-- 敦煌文化网站数据库初始化脚本
-- 创建时间: 2024
-- 包含: 用户登录表、预约表、留言表
-- ========================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS dunhuang_culture DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dunhuang_culture;

-- ========================================
-- 表1: 用户登录表
-- ========================================
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(255) NOT NULL COMMENT '密码(加密存储)',
    email VARCHAR(100) UNIQUE NOT NULL COMMENT '邮箱',
    phone VARCHAR(20) UNIQUE COMMENT '手机号',
    real_name VARCHAR(50) COMMENT '真实姓名',
    id_card VARCHAR(18) COMMENT '身份证号',
    user_type ENUM('普通游客', '学生', '老人', '军人', '残疾人', '管理员') DEFAULT '普通游客' COMMENT '用户类型',
    avatar_url VARCHAR(255) COMMENT '头像URL',
    status ENUM('正常', '禁用') DEFAULT '正常' COMMENT '账号状态',
    last_login_time TIMESTAMP NULL COMMENT '最后登录时间',
    last_login_ip VARCHAR(50) COMMENT '最后登录IP',
    total_visits INT DEFAULT 0 COMMENT '参观次数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户登录表';

-- ========================================
-- 表2: 预约表
-- ========================================
DROP TABLE IF EXISTS reservations;
CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '预约ID',
    order_number VARCHAR(50) UNIQUE NOT NULL COMMENT '预约订单号',
    user_id INT NOT NULL COMMENT '用户ID',
    visitor_name VARCHAR(50) NOT NULL COMMENT '访客姓名',
    visitor_phone VARCHAR(20) NOT NULL COMMENT '访客手机',
    visitor_email VARCHAR(100) COMMENT '访客邮箱',
    id_card VARCHAR(18) COMMENT '身份证号',
    visit_date DATE NOT NULL COMMENT '参观日期',
    visit_time ENUM('上午(8:00-12:00)', '下午(13:00-17:00)') NOT NULL COMMENT '参观时段',
    ticket_type ENUM('旺季全价票', '旺季优惠票', '淡季全价票', '淡季优惠票', '免费票') NOT NULL COMMENT '票种',
    ticket_quantity INT DEFAULT 1 COMMENT '票数',
    unit_price DECIMAL(10,2) NOT NULL COMMENT '单价',
    total_price DECIMAL(10,2) NOT NULL COMMENT '总价',
    group_type ENUM('散客', '团队') DEFAULT '散客' COMMENT '游客类型',
    group_size INT DEFAULT 1 COMMENT '团队人数',
    need_guide BOOLEAN DEFAULT FALSE COMMENT '是否需要讲解',
    need_wheelchair BOOLEAN DEFAULT FALSE COMMENT '是否需要轮椅',
    special_requirements TEXT COMMENT '特殊需求',
    payment_status ENUM('未支付', '已支付', '已退款') DEFAULT '未支付' COMMENT '支付状态',
    payment_method ENUM('微信', '支付宝', '银行卡', '现场支付') COMMENT '支付方式',
    payment_time TIMESTAMP NULL COMMENT '支付时间',
    reservation_status ENUM('待确认', '已确认', '已完成', '已取消', '已过期') DEFAULT '待确认' COMMENT '预约状态',
    cancel_reason VARCHAR(255) COMMENT '取消原因',
    qr_code VARCHAR(255) COMMENT '二维码URL',
    remarks TEXT COMMENT '备注',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '预约时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_order_number (order_number),
    INDEX idx_user_id (user_id),
    INDEX idx_visit_date (visit_date),
    INDEX idx_status (reservation_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约表';

-- ========================================
-- 表3: 留言表
-- ========================================
DROP TABLE IF EXISTS messages;
CREATE TABLE messages (
    message_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '留言ID',
    user_id INT COMMENT '用户ID(未登录则为NULL)',
    visitor_name VARCHAR(50) NOT NULL COMMENT '留言者姓名',
    visitor_email VARCHAR(100) NOT NULL COMMENT '留言者邮箱',
    visitor_phone VARCHAR(20) COMMENT '留言者手机',
    subject VARCHAR(200) NOT NULL COMMENT '留言主题',
    message_type ENUM('参观咨询', '预约问题', '建议反馈', '投诉举报', '表扬感谢', '其他') DEFAULT '参观咨询' COMMENT '留言类型',
    content TEXT NOT NULL COMMENT '留言内容',
    attachment_url VARCHAR(255) COMMENT '附件URL',
    ip_address VARCHAR(50) COMMENT 'IP地址',
    status ENUM('待处理', '处理中', '已回复', '已关闭') DEFAULT '待处理' COMMENT '处理状态',
    priority ENUM('低', '中', '高', '紧急') DEFAULT '中' COMMENT '优先级',
    reply_content TEXT COMMENT '回复内容',
    replied_by VARCHAR(50) COMMENT '回复人',
    replied_at TIMESTAMP NULL COMMENT '回复时间',
    is_public BOOLEAN DEFAULT FALSE COMMENT '是否公开显示',
    rating INT CHECK (rating >= 1 AND rating <= 5) COMMENT '满意度评分(1-5)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '留言时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_type (message_type),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='留言表';

-- ========================================
-- 插入测试数据
-- ========================================

-- 插入测试用户 (密码为 123456 的MD5加密值)
INSERT INTO users (username, password, email, phone, real_name, user_type) VALUES
('admin', 'e10adc3949ba59abbe56e057f20f883e', 'admin@dunhuang.com', '13900000000', '管理员', '管理员'),
('zhangsan', 'e10adc3949ba59abbe56e057f20f883e', 'zhangsan@example.com', '13800000001', '张三', '普通游客'),
('lisi', 'e10adc3949ba59abbe56e057f20f883e', 'lisi@example.com', '13800000002', '李四', '学生');

-- 插入测试预约
INSERT INTO reservations (order_number, user_id, visitor_name, visitor_phone, visitor_email, visit_date, visit_time, ticket_type, ticket_quantity, unit_price, total_price, payment_status, reservation_status) VALUES
('DH20240101001', 2, '张三', '13800000001', 'zhangsan@example.com', '2024-05-15', '上午(8:00-12:00)', '旺季全价票', 2, 238.00, 476.00, '已支付', '已确认'),
('DH20240101002', 3, '李四', '13800000002', 'lisi@example.com', '2024-05-20', '下午(13:00-17:00)', '旺季优惠票', 1, 148.00, 148.00, '已支付', '已确认');

-- 插入测试留言
INSERT INTO messages (user_id, visitor_name, visitor_email, visitor_phone, subject, message_type, content, status) VALUES
(2, '张三', 'zhangsan@example.com', '13800000001', '关于参观时间的咨询', '参观咨询', '请问旺季的开放时间具体是几点到几点？', '待处理'),
(3, '李四', 'lisi@example.com', '13800000002', '网站建议', '建议反馈', '希望能增加在线支付功能，方便游客预约', '待处理'),
(NULL, '王五', 'wangwu@example.com', '13800000003', '预约问题', '预约问题', '我预约成功了，但是没有收到确认邮件', '待处理');

-- ========================================
-- 查询示例
-- ========================================

-- 查询所有用户
-- SELECT * FROM users;

-- 查询所有预约记录
-- SELECT * FROM reservations;

-- 查询所有留言
-- SELECT * FROM messages;

-- 查询某个用户的所有预约
-- SELECT * FROM reservations WHERE user_id = 2;

-- 查询待处理的留言
-- SELECT * FROM messages WHERE status = '待处理';

-- 查询某日期的预约统计
-- SELECT visit_date, COUNT(*) as total, SUM(ticket_quantity) as total_tickets, SUM(total_price) as total_revenue
-- FROM reservations 
-- WHERE visit_date = '2024-05-15'
-- GROUP BY visit_date;
