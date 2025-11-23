# 敦煌文化网站数据库设计文档

## 数据库概述

数据库名称: `dunhuang_culture`
字符集: `utf8mb4`
排序规则: `utf8mb4_unicode_ci`

---

## 数据表结构

### 1. 用户登录表 (users)

**功能**: 存储用户注册、登录信息

| 字段名 | 类型 | 说明 | 备注 |
|--------|------|------|------|
| user_id | INT | 用户ID | 主键,自增 |
| username | VARCHAR(50) | 用户名 | 唯一,必填 |
| password | VARCHAR(255) | 密码 | MD5/SHA256加密 |
| email | VARCHAR(100) | 邮箱 | 唯一,必填 |
| phone | VARCHAR(20) | 手机号 | 唯一 |
| real_name | VARCHAR(50) | 真实姓名 | |
| id_card | VARCHAR(18) | 身份证号 | |
| user_type | ENUM | 用户类型 | 普通游客/学生/老人/军人/残疾人/管理员 |
| avatar_url | VARCHAR(255) | 头像URL | |
| status | ENUM | 账号状态 | 正常/禁用 |
| last_login_time | TIMESTAMP | 最后登录时间 | |
| last_login_ip | VARCHAR(50) | 最后登录IP | |
| total_visits | INT | 参观次数 | 默认0 |
| created_at | TIMESTAMP | 注册时间 | 自动生成 |
| updated_at | TIMESTAMP | 更新时间 | 自动更新 |

**索引**:
- PRIMARY KEY: user_id
- UNIQUE: username, email, phone
- INDEX: username, email, phone

---

### 2. 预约表 (reservations)

**功能**: 存储游客预约信息和订单

| 字段名 | 类型 | 说明 | 备注 |
|--------|------|------|------|
| reservation_id | INT | 预约ID | 主键,自增 |
| order_number | VARCHAR(50) | 订单号 | 唯一,格式:DH+日期+流水号 |
| user_id | INT | 用户ID | 外键关联users表 |
| visitor_name | VARCHAR(50) | 访客姓名 | 必填 |
| visitor_phone | VARCHAR(20) | 访客手机 | 必填 |
| visitor_email | VARCHAR(100) | 访客邮箱 | |
| id_card | VARCHAR(18) | 身份证号 | |
| visit_date | DATE | 参观日期 | 必填 |
| visit_time | ENUM | 参观时段 | 上午/下午 |
| ticket_type | ENUM | 票种 | 旺季全价/旺季优惠/淡季全价/淡季优惠/免费 |
| ticket_quantity | INT | 票数 | 默认1 |
| unit_price | DECIMAL(10,2) | 单价 | |
| total_price | DECIMAL(10,2) | 总价 | |
| group_type | ENUM | 游客类型 | 散客/团队 |
| group_size | INT | 团队人数 | |
| need_guide | BOOLEAN | 是否需要讲解 | |
| need_wheelchair | BOOLEAN | 是否需要轮椅 | |
| special_requirements | TEXT | 特殊需求 | |
| payment_status | ENUM | 支付状态 | 未支付/已支付/已退款 |
| payment_method | ENUM | 支付方式 | 微信/支付宝/银行卡/现场支付 |
| payment_time | TIMESTAMP | 支付时间 | |
| reservation_status | ENUM | 预约状态 | 待确认/已确认/已完成/已取消/已过期 |
| cancel_reason | VARCHAR(255) | 取消原因 | |
| qr_code | VARCHAR(255) | 二维码URL | 用于入园验证 |
| remarks | TEXT | 备注 | |
| created_at | TIMESTAMP | 预约时间 | 自动生成 |
| updated_at | TIMESTAMP | 更新时间 | 自动更新 |

**索引**:
- PRIMARY KEY: reservation_id
- UNIQUE: order_number
- FOREIGN KEY: user_id -> users(user_id)
- INDEX: order_number, user_id, visit_date, reservation_status

---

### 3. 留言表 (messages)

**功能**: 存储用户留言和反馈信息

| 字段名 | 类型 | 说明 | 备注 |
|--------|------|------|------|
| message_id | INT | 留言ID | 主键,自增 |
| user_id | INT | 用户ID | 外键,可为NULL(未登录用户) |
| visitor_name | VARCHAR(50) | 留言者姓名 | 必填 |
| visitor_email | VARCHAR(100) | 留言者邮箱 | 必填 |
| visitor_phone | VARCHAR(20) | 留言者手机 | |
| subject | VARCHAR(200) | 留言主题 | 必填 |
| message_type | ENUM | 留言类型 | 参观咨询/预约问题/建议反馈/投诉举报/表扬感谢/其他 |
| content | TEXT | 留言内容 | 必填 |
| attachment_url | VARCHAR(255) | 附件URL | |
| ip_address | VARCHAR(50) | IP地址 | |
| status | ENUM | 处理状态 | 待处理/处理中/已回复/已关闭 |
| priority | ENUM | 优先级 | 低/中/高/紧急 |
| reply_content | TEXT | 回复内容 | |
| replied_by | VARCHAR(50) | 回复人 | |
| replied_at | TIMESTAMP | 回复时间 | |
| is_public | BOOLEAN | 是否公开显示 | 用于FAQ展示 |
| rating | INT | 满意度评分 | 1-5分 |
| created_at | TIMESTAMP | 留言时间 | 自动生成 |
| updated_at | TIMESTAMP | 更新时间 | 自动更新 |

**索引**:
- PRIMARY KEY: message_id
- FOREIGN KEY: user_id -> users(user_id)
- INDEX: user_id, status, message_type, created_at

---

## 表关系图

```
users (用户登录表)
  |
  ├── 1:N ──> reservations (预约表)
  |
  └── 1:N ──> messages (留言表)
```

---

## 使用说明

### 1. 初始化数据库

```bash
# 方法1: 使用MySQL命令行
mysql -u root -p < init.sql

# 方法2: 使用phpMyAdmin
# 导入 init.sql 文件

# 方法3: 使用Navicat等工具
# 执行 init.sql 脚本
```

### 2. 测试账号

| 用户名 | 密码 | 类型 | 邮箱 |
|--------|------|------|------|
| admin | 123456 | 管理员 | admin@dunhuang.com |
| zhangsan | 123456 | 普通游客 | zhangsan@example.com |
| lisi | 123456 | 学生 | lisi@example.com |

**注意**: 密码已使用MD5加密存储

### 3. 常用查询

```sql
-- 查询所有用户
SELECT * FROM users;

-- 查询某用户的所有预约
SELECT * FROM reservations WHERE user_id = 2;

-- 查询待处理的留言
SELECT * FROM messages WHERE status = '待处理';

-- 查询某日期的预约统计
SELECT 
    visit_date, 
    COUNT(*) as total_orders,
    SUM(ticket_quantity) as total_tickets,
    SUM(total_price) as total_revenue
FROM reservations 
WHERE visit_date = '2024-05-15'
GROUP BY visit_date;

-- 查询用户的参观历史
SELECT 
    r.order_number,
    r.visit_date,
    r.ticket_quantity,
    r.total_price,
    r.reservation_status
FROM reservations r
JOIN users u ON r.user_id = u.user_id
WHERE u.username = 'zhangsan'
ORDER BY r.visit_date DESC;
```

---

## 数据库配置

### MySQL配置示例 (config/database.php)

```php
<?php
return [
    'host' => 'localhost',
    'database' => 'dunhuang_culture',
    'username' => 'root',
    'password' => 'your_password',
    'charset' => 'utf8mb4',
    'port' => 3306
];
?>
```

### Node.js配置示例 (config/database.js)

```javascript
module.exports = {
    host: 'localhost',
    user: 'root',
    password: 'your_password',
    database: 'dunhuang_culture',
    charset: 'utf8mb4',
    port: 3306
};
```

---

## 注意事项

1. **密码安全**: 用户密码必须加密存储(MD5/SHA256/bcrypt)
2. **数据验证**: 在应用层进行数据验证,如邮箱格式、手机号格式、身份证号格式等
3. **事务处理**: 预约和支付操作需要使用事务保证数据一致性
4. **备份策略**: 建议每天定时备份数据库
5. **性能优化**: 对常用查询字段建立索引
6. **数据清理**: 定期清理过期的预约记录和已关闭的留言

---

## 扩展建议

### 可选的附加表:

1. **洞窟信息表** - 存储莫高窟各洞窟的详细信息
2. **壁画作品表** - 存储壁画艺术作品信息
3. **新闻文章表** - 存储网站新闻和文章
4. **图片库表** - 存储网站图片资源
5. **系统日志表** - 记录系统操作日志
6. **优惠券表** - 管理优惠券和促销活动

---

## Supabase 集成

本项目已集成 **Supabase** 作为云端数据库解决方案！

### ✅ 为什么选择 Supabase？

- 🚀 **无需本地 MySQL** - 云端托管，即开即用
- 🔐 **内置用户认证** - 支持邮箱、OAuth 等多种登录方式
- ⚡ **实时数据同步** - 数据变化自动推送
- 🌐 **RESTful API** - 自动生成 API 接口
- 📊 **可视化管理** - Web 控制台管理数据
- 🆓 **免费额度** - 适合中小型项目

### 📖 快速开始

已创建的 Supabase 项目：
- **项目名称**: dunhuang
- **项目 ID**: lxwkojcsyvwqbzmbxbpp
- **状态**: ✅ 活跃

**查看完整集成文档**: [SUPABASE_INTEGRATION.md](../SUPABASE_INTEGRATION.md)

### 🎯 推荐使用 Supabase

相比传统 MySQL 方案，Supabase 提供：

| 特性 | MySQL 本地 | Supabase 云端 |
|------|-----------|--------------|
| 部署难度 | 需要配置服务器 | 零配置，即时可用 |
| 用户认证 | 需要自己实现 | 内置完整认证系统 |
| API 接口 | 需要编写后端代码 | 自动生成 RESTful API |
| 数据同步 | 需要轮询或 WebSocket | 内置实时订阅 |
| 维护成本 | 需要自己维护 | 云端托管，自动备份 |
| 成本 | 服务器费用 | 免费额度充足 |

### 📝 数据表映射

本地 MySQL 表结构可以直接迁移到 Supabase：

#### 1. 用户表 (users)
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    user_type VARCHAR(50) DEFAULT '普通游客',
    avatar_url TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

#### 2. 预约表 (reservations)
```sql
CREATE TABLE reservations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    order_number VARCHAR(50) UNIQUE NOT NULL,
    visitor_name VARCHAR(50) NOT NULL,
    visitor_phone VARCHAR(20) NOT NULL,
    visitor_email VARCHAR(100),
    visit_date DATE NOT NULL,
    visit_time VARCHAR(20),
    ticket_type VARCHAR(50),
    ticket_quantity INT DEFAULT 1,
    total_price DECIMAL(10, 2),
    reservation_status VARCHAR(20) DEFAULT '待确认',
    payment_status VARCHAR(20) DEFAULT '未支付',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

#### 3. 留言表 (messages)
```sql
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    visitor_name VARCHAR(50) NOT NULL,
    visitor_email VARCHAR(100) NOT NULL,
    subject VARCHAR(200) NOT NULL,
    message_type VARCHAR(50),
    content TEXT NOT NULL,
    status VARCHAR(20) DEFAULT '待处理',
    reply_content TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

### 🔧 如何创建表

1. 访问 [Supabase 控制台](https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp)
2. 进入 "SQL Editor"
3. 复制上述 SQL 语句并执行
4. 或使用 "Table Editor" 可视化创建

### 📚 使用示例

查看 `auth-demo.html` 了解完整的用户认证和数据操作示例。

详细文档请参考: [SUPABASE_INTEGRATION.md](../SUPABASE_INTEGRATION.md)

---

## 更新日志

- 2024-11-21: ✅ 集成 Supabase 云端数据库
- 2024-01-01: 初始版本,创建三个基础表
