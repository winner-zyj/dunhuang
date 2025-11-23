# Supabase 完整配置指南

## 📋 当前配置状态

### ✅ 已配置项

- **Supabase URL**: `https://lxwkojcsyvwqbzmbxbpp.supabase.co`
- **Project ID**: `lxwkojcsyvwqbzmbxbpp`
- **Anon Key**: 已配置
- **配置文件**: `config/supabase.js`

### 📊 需要创建的数据表

1. **users** - 用户信息表 ✅ (应该已创建)
2. **messages** - 在线留言表 ⏳ (待创建)
3. **message_subjects** - 留言主题表 ⏳ (待创建)
4. **reservations** - 预约信息表 ⏳ (可选)

---

## 🚀 快速配置步骤

### 步骤 1：检查当前配置

访问配置检查工具：
```
http://localhost:8000/supabase-config-check.html
```

点击以下按钮进行检查：
- ✅ 测试连接
- ✅ 测试认证
- ✅ 测试数据库
- ✅ 检查所有表

---

### 步骤 2：创建在线留言表

#### 方法 A：使用 SQL Editor（推荐）

1. 打开 Supabase Dashboard：
   ```
   https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp
   ```

2. 点击左侧菜单 **SQL Editor**

3. 点击 **New Query**

4. 复制文件内容：`database/messages_table.sql`

5. 粘贴到编辑器并点击 **RUN**

#### 方法 B：使用快速指南

查看详细步骤：
```
database/QUICK_CREATE_GUIDE.md
database/CREATE_MESSAGES_IN_SUPABASE.md
```

---

### 步骤 3：验证配置

在配置检查工具中：

1. 点击 **🔍 检查所有表**
2. 确认所有表都显示 ✅
3. 点击 **👥 查看用户列表** 测试查询
4. 点击 **💬 查看留言列表** 测试查询

---

## 🔧 配置文件说明

### config/supabase.js

```javascript
const SUPABASE_CONFIG = {
    url: 'https://lxwkojcsyvwqbzmbxbpp.supabase.co',
    anonKey: 'your-anon-key-here'
};
```

**注意事项：**
- ✅ URL 格式正确
- ✅ Anon Key 已配置
- ⚠️ 不要将此文件提交到公开的 Git 仓库
- ⚠️ 生产环境建议使用环境变量

---

## 🔐 安全配置

### 1. Row Level Security (RLS)

所有数据表都应启用 RLS：

```sql
-- 启用 RLS
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
```

### 2. 访问策略

#### messages 表策略

```sql
-- 允许所有人插入留言
CREATE POLICY "public_insert_messages" 
    ON messages FOR INSERT 
    TO public 
    WITH CHECK (true);

-- 允许用户查看自己的留言
CREATE POLICY "users_view_own_messages" 
    ON messages FOR SELECT 
    TO authenticated 
    USING (auth.uid() = user_id);
```

#### users 表策略

```sql
-- 用户可以查看自己的信息
CREATE POLICY "users_view_own_profile" 
    ON users FOR SELECT 
    TO authenticated 
    USING (auth.uid() = id);

-- 用户可以更新自己的信息
CREATE POLICY "users_update_own_profile" 
    ON users FOR UPDATE 
    TO authenticated 
    USING (auth.uid() = id);
```

---

## 📊 数据表结构

### 1. users 表（用户信息）

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    username VARCHAR(50) UNIQUE,
    full_name VARCHAR(100),
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20),
    user_type VARCHAR(20) DEFAULT '普通游客',
    status VARCHAR(20) DEFAULT '正常',
    total_visits INTEGER DEFAULT 0,
    last_login_time TIMESTAMPTZ,
    last_login_ip VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### 2. messages 表（在线留言）

```sql
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id),
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255),
    subject VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    status VARCHAR(20) DEFAULT '待处理',
    reply TEXT,
    replied_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### 3. message_subjects 表（留言主题）

```sql
CREATE TABLE message_subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 🧪 测试配置

### 1. 测试认证功能

访问：`http://localhost:8000/login.html`

- 测试注册新用户
- 测试登录功能
- 检查用户数据是否保存到 `users` 表

### 2. 测试留言功能

访问：`http://localhost:8000/messages.html`

- 填写并提交留言
- 检查数据是否保存到 `messages` 表
- 登录后查看"我的留言"

### 3. 使用检查工具

访问：`http://localhost:8000/supabase-config-check.html`

- 测试所有连接
- 检查所有数据表
- 查看用户和留言数据

---

## 🔍 常见问题排查

### Q1: 连接失败

**症状**：API 连接测试失败

**解决方法**：
1. 检查网络连接
2. 确认 Supabase 项目是否暂停
3. 验证 URL 和 Anon Key 是否正确
4. 检查浏览器控制台错误信息

### Q2: 认证失败

**症状**：无法注册或登录

**解决方法**：
1. 检查是否启用了邮箱验证
2. 在 Supabase Dashboard → Authentication → Settings 中关闭邮箱验证
3. 检查 RLS 策略是否正确
4. 查看浏览器控制台错误

### Q3: 数据表不存在

**症状**：检查表时显示 ❌

**解决方法**：
1. 访问 Supabase Dashboard
2. 进入 SQL Editor
3. 执行建表脚本
4. 文件位置：`database/messages_table.sql`

### Q4: 权限不足

**症状**：提示 "new row violates row-level security policy"

**解决方法**：
1. 检查 RLS 策略是否正确设置
2. 在 Dashboard → Authentication → Policies 查看策略
3. 确保启用了 `public_insert` 策略

---

## 📦 备份和恢复

### 备份配置

使用配置检查工具的 **导出配置** 功能：
- 点击 **📥 导出配置** 按钮
- 保存 `supabase-config.json` 文件

### 备份数据

在 Supabase Dashboard：
1. 进入 **Database** → **Backups**
2. 点击 **Create backup**
3. 定期下载备份文件

---

## 🚀 性能优化

### 1. 创建索引

```sql
-- 用户表索引
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);

-- 留言表索引
CREATE INDEX idx_messages_user_id ON messages(user_id);
CREATE INDEX idx_messages_status ON messages(status);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);
```

### 2. 启用缓存

在前端代码中使用 localStorage 缓存用户信息：

```javascript
// 保存用户信息
localStorage.setItem('userProfile', JSON.stringify(profile));

// 读取用户信息
const cachedProfile = JSON.parse(localStorage.getItem('userProfile'));
```

---

## 📚 相关文档

- **配置检查工具**: `supabase-config-check.html`
- **留言表创建指南**: `database/CREATE_MESSAGES_IN_SUPABASE.md`
- **快速创建指南**: `database/QUICK_CREATE_GUIDE.md`
- **分步指南**: `database/STEP_BY_STEP.txt`
- **完整 SQL 脚本**: `database/messages_table.sql`

---

## 🎯 下一步操作

1. ✅ 打开配置检查工具测试连接
2. ⏳ 在 Supabase Dashboard 中创建留言表
3. ⏳ 验证所有功能正常
4. ⏳ 测试前端页面
5. ⏳ 配置邮件通知（可选）

---

## 📞 获取帮助

如遇到问题：
1. 查看配置检查工具的日志输出
2. 检查浏览器开发者工具 Console
3. 查看 Supabase Dashboard 的日志
4. 参考官方文档：https://supabase.com/docs

---

**配置完成后，你的敦煌文化网站将拥有完整的用户认证和在线留言功能！** 🎉
