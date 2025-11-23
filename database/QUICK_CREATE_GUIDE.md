# 🚀 快速创建指南（3分钟完成）

## 第一步：登录 Supabase

1. 打开：https://supabase.com/dashboard
2. 登录账号
3. 选择项目

---

## 第二步：打开 SQL Editor

1. 点击左侧菜单 **SQL Editor** (图标：`</>`)
2. 点击右上角 **New query** 按钮

---

## 第三步：复制粘贴 SQL

**完整 SQL 代码在这里 ↓** 

打开文件：`database/messages_table.sql`

或者复制下面的简化版：

```sql
-- 创建留言表
CREATE TABLE public.messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255),
    subject VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    status VARCHAR(20) DEFAULT '待处理',
    reply TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 创建主题表
CREATE TABLE public.message_subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0
);

-- 插入主题数据
INSERT INTO message_subjects (name, display_order) VALUES
    ('参观咨询', 1),
    ('文化交流', 2),
    ('活动建议', 3),
    ('投诉建议', 4),
    ('合作洽谈', 5),
    ('其他', 99);

-- 启用权限
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_subjects ENABLE ROW LEVEL SECURITY;

-- 允许所有人插入留言
CREATE POLICY "public_insert" ON messages FOR INSERT TO public WITH CHECK (true);

-- 允许所有人查看留言
CREATE POLICY "public_select" ON messages FOR SELECT TO public USING (true);

-- 允许查看主题
CREATE POLICY "public_subjects" ON message_subjects FOR SELECT TO public USING (true);
```

---

## 第四步：执行

1. 点击右下角 **RUN** 按钮
2. 等待几秒钟
3. 看到 ✅ **Success** 表示成功！

---

## 第五步：验证

在 SQL Editor 中执行：

```sql
SELECT * FROM messages;
SELECT * FROM message_subjects;
```

能看到数据就成功了！

---

## 第六步：测试前端

1. 打开：http://localhost:8000/messages.html
2. 填写表单提交
3. 返回 Supabase 刷新，应该能看到新数据

---

## ✅ 完成！

现在你的数据库中有：

- ✅ `messages` 表 - 存储留言数据
- ✅ `message_subjects` 表 - 存储 6 个主题
- ✅ RLS 权限已配置
- ✅ 前端可以正常使用

---

## 🔍 查看数据

### 方法1：Table Editor（推荐）
1. 点击左侧 **Table Editor**
2. 选择 `messages` 或 `message_subjects`
3. 可以直接查看、编辑数据

### 方法2：SQL Query
```sql
-- 查看所有留言
SELECT * FROM messages ORDER BY created_at DESC;

-- 查看待处理的留言
SELECT * FROM messages WHERE status = '待处理';

-- 查看今天的留言
SELECT * FROM messages WHERE created_at::date = CURRENT_DATE;
```

---

## 📝 手动回复留言

在 Table Editor 或用 SQL：

```sql
UPDATE messages 
SET 
    reply = '感谢您的咨询！我们会尽快为您安排...',
    status = '已回复'
WHERE id = '留言的ID';
```

---

**就这么简单！如有问题，查看完整指南：CREATE_MESSAGES_IN_SUPABASE.md**
