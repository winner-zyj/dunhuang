# 敦煌文化项目 - Supabase 集成指南

## 📋 目录
- [项目信息](#项目信息)
- [快速开始](#快速开始)
- [配置说明](#配置说明)
- [使用指南](#使用指南)
- [数据库设计](#数据库设计)
- [示例代码](#示例代码)
- [常见问题](#常见问题)

---

## 🎯 项目信息

### Supabase 项目详情
- **项目名称**: dunhuang
- **项目ID**: lxwkojcsyvwqbzmbxbpp
- **区域**: ap-southeast-1 (新加坡)
- **状态**: ✅ 活跃
- **数据库版本**: PostgreSQL 17
- **API URL**: https://lxwkojcsyvwqbzmbxbpp.supabase.co

### 已配置的密钥
- ✅ Anon Key (匿名密钥) - 已配置
- ✅ API URL - 已配置

---

## 🚀 快速开始

### 1. 文件结构
```
dunhuang/
├── config/
│   └── supabase.js          # Supabase 配置文件
├── js/
│   └── supabase-client.js   # Supabase 客户端封装
├── auth-demo.html           # 认证功能演示页面
└── SUPABASE_INTEGRATION.md  # 本文档
```

### 2. 在 HTML 中引入
```html
<!-- 1. 引入 Supabase JS SDK -->
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>

<!-- 2. 引入配置文件 -->
<script src="config/supabase.js"></script>

<!-- 3. 引入 Supabase 客户端 -->
<script src="js/supabase-client.js"></script>
```

### 3. 查看演示
打开 `auth-demo.html` 查看完整的用户认证功能演示。

---

## ⚙️ 配置说明

### 配置文件位置
`config/supabase.js`

```javascript
const SUPABASE_CONFIG = {
    url: 'https://lxwkojcsyvwqbzmbxbpp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
};
```

### 客户端初始化
客户端会在 `js/supabase-client.js` 中自动初始化，并暴露以下全局对象：
- `window.supabaseClient` - Supabase 原生客户端
- `window.supabaseAuth` - 认证功能封装
- `window.supabaseDB` - 数据库操作封装

---

## 📖 使用指南

### 用户认证 (Authentication)

#### 1. 用户注册
```javascript
const result = await supabaseAuth.signUp('user@example.com', 'password123', {
    full_name: '张三',
    user_type: '普通游客'
});

if (result.success) {
    console.log('注册成功:', result.data);
} else {
    console.error('注册失败:', result.error);
}
```

#### 2. 用户登录
```javascript
const result = await supabaseAuth.signIn('user@example.com', 'password123');

if (result.success) {
    console.log('登录成功:', result.data);
    console.log('用户信息:', result.data.user);
    console.log('会话信息:', result.data.session);
}
```

#### 3. 用户登出
```javascript
const result = await supabaseAuth.signOut();

if (result.success) {
    console.log('登出成功');
}
```

#### 4. 获取当前用户
```javascript
const result = await supabaseAuth.getCurrentUser();

if (result.success && result.user) {
    console.log('当前用户:', result.user);
}
```

#### 5. 获取当前会话
```javascript
const result = await supabaseAuth.getSession();

if (result.success && result.session) {
    console.log('当前会话:', result.session);
}
```

#### 6. 监听认证状态变化
```javascript
const subscription = supabaseAuth.onAuthStateChange((event, session) => {
    console.log('认证状态:', event);
    
    if (event === 'SIGNED_IN') {
        console.log('用户已登录:', session.user);
    } else if (event === 'SIGNED_OUT') {
        console.log('用户已登出');
    }
});

// 取消订阅
// subscription.unsubscribe();
```

#### 7. 重置密码
```javascript
const result = await supabaseAuth.resetPassword('user@example.com');

if (result.success) {
    console.log('密码重置邮件已发送');
}
```

#### 8. 更新用户信息
```javascript
const result = await supabaseAuth.updateUser({
    data: {
        full_name: '李四',
        phone: '13800138000'
    }
});

if (result.success) {
    console.log('用户信息已更新:', result.data);
}
```

### 数据库操作 (Database)

#### 1. 查询数据
```javascript
// 查询所有用户
const result = await supabaseDB.select('users', '*');

// 查询特定字段
const result = await supabaseDB.select('users', 'id, username, email');

// 带条件查询
const result = await supabaseDB.select('users', '*', { 
    user_type: '普通游客' 
});

if (result.success) {
    console.log('查询结果:', result.data);
}
```

#### 2. 插入数据
```javascript
const result = await supabaseDB.insert('reservations', {
    visitor_name: '张三',
    visitor_phone: '13800138000',
    visitor_email: 'zhangsan@example.com',
    visit_date: '2024-05-15',
    visit_time: '上午',
    ticket_type: '旺季全价',
    ticket_quantity: 2,
    total_price: 360.00,
    reservation_status: '待确认'
});

if (result.success) {
    console.log('插入成功:', result.data);
}
```

#### 3. 更新数据
```javascript
const result = await supabaseDB.update(
    'reservations',
    { 
        reservation_status: '已确认',
        payment_status: '已支付'
    },
    { 
        order_number: 'DH20240515001' 
    }
);

if (result.success) {
    console.log('更新成功:', result.data);
}
```

#### 4. 删除数据
```javascript
const result = await supabaseDB.delete('messages', { 
    message_id: 123 
});

if (result.success) {
    console.log('删除成功');
}
```

#### 5. Upsert 操作（插入或更新）
```javascript
const result = await supabaseDB.upsert('users', {
    id: 1,
    username: 'zhangsan',
    email: 'zhangsan@example.com'
});

if (result.success) {
    console.log('Upsert 成功:', result.data);
}
```

### 高级查询（使用原生客户端）

```javascript
// 复杂查询示例
const { data, error } = await supabaseClient
    .from('reservations')
    .select(`
        *,
        users (
            username,
            email
        )
    `)
    .eq('visit_date', '2024-05-15')
    .gte('total_price', 100)
    .order('created_at', { ascending: false })
    .limit(10);

if (!error) {
    console.log('查询结果:', data);
}
```

---

## 🗄️ 数据库设计

### 建议的表结构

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

### 在 Supabase 控制台创建表

1. 访问 Supabase 控制台
2. 选择 "dunhuang" 项目
3. 进入 "Table Editor"
4. 点击 "New table" 创建表
5. 或使用 SQL Editor 执行上述 SQL 语句

---

## 💡 示例代码

### 完整的预约功能示例

```javascript
// 创建预约
async function createReservation(formData) {
    // 1. 检查用户是否登录
    const userResult = await supabaseAuth.getCurrentUser();
    
    // 2. 生成订单号
    const orderNumber = 'DH' + new Date().getTime();
    
    // 3. 准备预约数据
    const reservationData = {
        user_id: userResult.user?.id,
        order_number: orderNumber,
        visitor_name: formData.name,
        visitor_phone: formData.phone,
        visitor_email: formData.email,
        visit_date: formData.date,
        visit_time: formData.time,
        ticket_type: formData.ticketType,
        ticket_quantity: formData.quantity,
        total_price: calculatePrice(formData.ticketType, formData.quantity),
        reservation_status: '待确认'
    };
    
    // 4. 插入数据库
    const result = await supabaseDB.insert('reservations', reservationData);
    
    if (result.success) {
        alert('预约成功！订单号：' + orderNumber);
        return result.data;
    } else {
        alert('预约失败：' + result.error);
        return null;
    }
}

// 计算价格
function calculatePrice(ticketType, quantity) {
    const prices = {
        '旺季全价': 180,
        '旺季优惠': 90,
        '淡季全价': 120,
        '淡季优惠': 60
    };
    return (prices[ticketType] || 0) * quantity;
}

// 使用示例
const formData = {
    name: '张三',
    phone: '13800138000',
    email: 'zhangsan@example.com',
    date: '2024-05-15',
    time: '上午',
    ticketType: '旺季全价',
    quantity: 2
};

createReservation(formData);
```

### 用户留言功能示例

```javascript
// 提交留言
async function submitMessage(formData) {
    const userResult = await supabaseAuth.getCurrentUser();
    
    const messageData = {
        user_id: userResult.user?.id,
        visitor_name: formData.name,
        visitor_email: formData.email,
        subject: formData.subject,
        message_type: formData.type || '其他',
        content: formData.content,
        status: '待处理'
    };
    
    const result = await supabaseDB.insert('messages', messageData);
    
    if (result.success) {
        alert('留言提交成功！');
        return result.data;
    } else {
        alert('留言提交失败：' + result.error);
        return null;
    }
}
```

---

## ❓ 常见问题

### 1. 如何在 Supabase 控制台查看数据？
- 访问 https://supabase.com
- 登录后选择 "dunhuang" 项目
- 点击 "Table Editor" 查看和管理数据

### 2. 如何启用 Row Level Security (RLS)？
```sql
-- 为用户表启用 RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- 创建策略：用户只能查看和修改自己的数据
CREATE POLICY "Users can view own data"
ON users FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Users can update own data"
ON users FOR UPDATE
USING (auth.uid() = id);
```

### 3. 如何设置邮箱验证？
在 Supabase 控制台：
1. Authentication > Settings
2. 启用 "Enable email confirmations"
3. 配置邮件模板

### 4. 如何处理跨域问题？
Supabase 默认支持 CORS，无需额外配置。

### 5. 如何查看日志？
在 Supabase 控制台：
1. Logs
2. 选择要查看的日志类型（API、Database、Auth 等）

### 6. 性能优化建议
- 为常用查询字段创建索引
- 使用 RLS 控制数据访问
- 合理使用 select() 只查询需要的字段
- 对大量数据使用分页查询

---

## 🔗 相关链接

- [Supabase 官方文档](https://supabase.com/docs)
- [Supabase JavaScript 客户端文档](https://supabase.com/docs/reference/javascript)
- [PostgreSQL 文档](https://www.postgresql.org/docs/)
- [项目控制台](https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp)

---

## 📝 更新日志

- 2024-11-21: 初始化 Supabase 集成
  - ✅ 配置文件创建
  - ✅ 客户端封装完成
  - ✅ 认证功能演示页面
  - ✅ 文档编写完成

---

## 💬 支持

如有问题，请：
1. 查看本文档的常见问题部分
2. 查阅 Supabase 官方文档
3. 在项目中创建 Issue

---

**祝您使用愉快！** 🎉
