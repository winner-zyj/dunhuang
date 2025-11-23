# 🚀 Supabase 快速配置指南

## 第一步：在 Supabase 控制台创建数据表

### 方法 1：使用 SQL Editor（推荐）

1. **打开 Supabase 控制台**
   - 访问：https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp
   - 登录您的账号

2. **执行 SQL 脚本**
   - 点击左侧菜单 **"SQL Editor"**
   - 点击 **"New query"**
   - 复制 `database/supabase_schema.sql` 文件的全部内容
   - 粘贴到 SQL 编辑器
   - 点击右下角 **"Run"** 按钮执行

3. **验证表创建**
   - 点击左侧菜单 **"Table Editor"**
   - 应该看到以下表：
     - ✅ users
     - ✅ reservations
     - ✅ messages
     - ✅ ticket_prices

### 方法 2：使用 Table Editor（可视化）

如果您不熟悉 SQL，可以手动创建表：

1. 点击左侧菜单 **"Table Editor"**
2. 点击 **"New table"**
3. 按照 `database/README.md` 中的表结构手动创建

---

## 第二步：在项目中使用 Supabase

### 1. 引入必要的文件

在您的 HTML 文件 `<head>` 部分添加：

```html
<!-- Supabase JS SDK -->
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>

<!-- Supabase 配置 -->
<script src="config/supabase.js"></script>

<!-- Supabase 客户端 -->
<script src="js/supabase-client.js"></script>
```

### 2. 查看演示页面

打开 `auth-demo.html` 查看完整的用户认证演示。

访问方式：
```
http://localhost:8000/auth-demo.html
```

---

## 第三步：常用功能示例

### 用户注册
```javascript
const result = await supabaseAuth.signUp(
    'user@example.com', 
    'password123',
    {
        full_name: '张三',
        user_type: '普通游客'
    }
);
```

### 用户登录
```javascript
const result = await supabaseAuth.signIn(
    'user@example.com',
    'password123'
);
```

### 创建预约
```javascript
const result = await supabaseDB.insert('reservations', {
    order_number: 'DH' + Date.now(),
    visitor_name: '张三',
    visitor_phone: '13800138000',
    visitor_email: 'zhangsan@example.com',
    visit_date: '2024-05-15',
    visit_time: '上午',
    ticket_type: '旺季全价',
    ticket_quantity: 2,
    total_price: 360.00
});
```

### 查询预约
```javascript
const result = await supabaseDB.select('reservations', '*', {
    visitor_phone: '13800138000'
});
```

---

## 📚 更多文档

- **完整集成指南**: [SUPABASE_INTEGRATION.md](SUPABASE_INTEGRATION.md)
- **数据库设计**: [database/README.md](database/README.md)
- **SQL 脚本**: [database/supabase_schema.sql](database/supabase_schema.sql)

---

## 🔗 快捷链接

| 功能 | 链接 |
|------|------|
| Supabase 控制台 | https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp |
| Table Editor | https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/editor |
| SQL Editor | https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/sql |
| Authentication | https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/auth/users |
| API Docs | https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/api |

---

## ✅ 检查清单

完成以下步骤即可开始使用：

- [ ] 在 SQL Editor 中执行 `database/supabase_schema.sql`
- [ ] 在 Table Editor 中验证表已创建
- [ ] 在 HTML 中引入 Supabase 相关脚本
- [ ] 测试 `auth-demo.html` 页面
- [ ] 尝试注册一个测试账号
- [ ] 尝试登录测试账号
- [ ] 查看数据是否正确保存

---

## 🎉 恭喜！

Supabase 配置完成后，您的敦煌文化项目就拥有了：

✅ 云端数据库
✅ 用户认证系统
✅ 实时数据同步
✅ RESTful API
✅ 可视化数据管理

开始构建您的应用吧！
