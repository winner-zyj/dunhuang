# 在 Supabase 后台创建在线留言表

## 📋 准备工作

1. 打开浏览器，访问：https://supabase.com/dashboard
2. 登录你的账号
3. 选择项目：`lxwkojcsyvwqbzmbxbpp`

---

## 方法一：使用 SQL Editor（推荐 - 最快）

### 步骤 1：打开 SQL Editor

1. 在左侧菜单中，点击 **SQL Editor** (带有 `</>` 图标)
2. 点击右上角的 **New Query** 按钮

### 步骤 2：复制并执行 SQL

将以下 SQL 代码复制粘贴到编辑器中：

```sql
-- 创建在线留言表
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    
    -- 留言者信息
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255),
    
    -- 留言内容
    subject VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    
    -- 状态管理
    status VARCHAR(20) DEFAULT '待处理',
    reply TEXT,
    replied_at TIMESTAMP WITH TIME ZONE,
    replied_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    
    -- 其他信息
    ip_address VARCHAR(50),
    user_agent TEXT,
    
    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建留言主题分类表
CREATE TABLE IF NOT EXISTS public.message_subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_messages_user_id ON public.messages(user_id);
CREATE INDEX idx_messages_email ON public.messages(email);
CREATE INDEX idx_messages_status ON public.messages(status);
CREATE INDEX idx_messages_created_at ON public.messages(created_at DESC);

-- 自动更新 updated_at 的触发器
CREATE OR REPLACE FUNCTION update_messages_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_messages_updated_at
    BEFORE UPDATE ON public.messages
    FOR EACH ROW
    EXECUTE FUNCTION update_messages_updated_at();

-- 插入默认主题
INSERT INTO public.message_subjects (name, description, display_order) VALUES
    ('参观咨询', '关于参观时间、门票等咨询', 1),
    ('文化交流', '敦煌文化相关交流讨论', 2),
    ('活动建议', '对展览活动的建议', 3),
    ('投诉建议', '对服务或设施的投诉建议', 4),
    ('合作洽谈', '商务合作、学术合作等', 5),
    ('其他', '其他类型的留言', 99)
ON CONFLICT (name) DO NOTHING;

-- 启用 RLS
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_subjects ENABLE ROW LEVEL SECURITY;

-- RLS 策略：任何人都可以插入留言
CREATE POLICY "anyone_can_insert_messages"
    ON public.messages
    FOR INSERT
    TO public
    WITH CHECK (true);

-- RLS 策略：任何人都可以查看留言（可根据需要调整）
CREATE POLICY "anyone_can_view_messages"
    ON public.messages
    FOR SELECT
    TO public
    USING (true);

-- RLS 策略：用户可以更新自己的留言
CREATE POLICY "users_can_update_own_messages"
    ON public.messages
    FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- RLS 策略：任何人都可以查看主题
CREATE POLICY "anyone_can_view_subjects"
    ON public.message_subjects
    FOR SELECT
    TO public
    USING (is_active = true);

-- 插入测试数据
INSERT INTO public.messages (name, phone, email, subject, content) VALUES
    ('张三', '13800138000', 'zhangsan@example.com', '参观咨询', '请问莫高窟的开放时间是什么时候？'),
    ('李四', '13900139000', 'lisi@example.com', '文化交流', '敦煌壁画的艺术风格令人惊叹！'),
    ('王五', '13700137000', 'wangwu@example.com', '活动建议', '建议增加语音导览服务');
```

### 步骤 3：执行 SQL

1. 点击右下角的 **Run** 按钮（或按 `Ctrl + Enter`）
2. 等待执行完成
3. 看到 **Success** 提示即表示创建成功 ✅

### 步骤 4：验证创建结果

在 SQL Editor 中执行：

```sql
-- 查看表结构
SELECT * FROM messages LIMIT 5;
SELECT * FROM message_subjects;
```

---

## 方法二：使用 Table Editor（图形化界面）

如果你更喜欢可视化操作：

### 步骤 1：创建 messages 表

1. 点击左侧菜单 **Table Editor**
2. 点击右上角 **New Table**
3. 填写表名：`messages`
4. 添加以下列：

#### 基础字段
| 列名 | 类型 | 默认值 | 可为空 | 主键 | 说明 |
|------|------|--------|--------|------|------|
| id | uuid | gen_random_uuid() | ❌ | ✅ | 主键 |
| user_id | uuid | - | ✅ | ❌ | 外键 → auth.users |
| name | varchar | - | ❌ | ❌ | 姓名 |
| phone | varchar | - | ✅ | ❌ | 电话 |
| email | varchar | - | ✅ | ❌ | 邮箱 |
| subject | varchar | - | ❌ | ❌ | 主题 |
| content | text | - | ❌ | ❌ | 内容 |
| status | varchar | '待处理' | ❌ | ❌ | 状态 |
| reply | text | - | ✅ | ❌ | 回复 |
| replied_at | timestamptz | - | ✅ | ❌ | 回复时间 |
| replied_by | uuid | - | ✅ | ❌ | 回复人 |
| ip_address | varchar | - | ✅ | ❌ | IP地址 |
| user_agent | text | - | ✅ | ❌ | 浏览器 |
| created_at | timestamptz | now() | ❌ | ❌ | 创建时间 |
| updated_at | timestamptz | now() | ❌ | ❌ | 更新时间 |

5. 点击 **Save** 保存

### 步骤 2：创建 message_subjects 表

1. 再次点击 **New Table**
2. 表名：`message_subjects`
3. 添加以下列：

| 列名 | 类型 | 默认值 | 可为空 | 主键 |
|------|------|--------|--------|------|
| id | int4 | 自增 | ❌ | ✅ |
| name | varchar | - | ❌ | ❌ |
| description | text | - | ✅ | ❌ |
| is_active | bool | true | ❌ | ❌ |
| display_order | int4 | 0 | ❌ | ❌ |
| created_at | timestamptz | now() | ❌ | ❌ |

4. 点击 **Save** 保存

### 步骤 3：添加数据

在 **Table Editor** 中：

1. 选择 `message_subjects` 表
2. 点击 **Insert** → **Insert row**
3. 手动添加 6 个主题数据

---

## ✅ 验证安装

### 1. 查看表结构

1. 点击 **Table Editor**
2. 应该能看到：
   - ✅ messages 表（带有所有字段）
   - ✅ message_subjects 表（带有 6 条数据）

### 2. 测试插入数据

在 **Table Editor** 中：
1. 选择 `messages` 表
2. 点击 **Insert row**
3. 填写测试数据：
   - name: 测试用户
   - subject: 参观咨询
   - content: 这是一条测试留言
4. 点击 **Save**
5. 能成功保存即表示配置正确 ✅

### 3. 在网页中测试

1. 访问：http://localhost:8000/messages.html
2. 填写留言表单
3. 点击提交
4. 返回 Supabase Dashboard 查看数据是否保存成功

---

## 📊 表结构说明

### messages 表（在线留言）

```
messages
├── id (UUID) - 留言ID
├── user_id (UUID) - 用户ID（可为空，支持匿名）
├── name (文本) - 姓名 *必填
├── phone (文本) - 电话
├── email (文本) - 邮箱
├── subject (文本) - 主题 *必填
├── content (长文本) - 留言内容 *必填
├── status (文本) - 状态（待处理/已回复/已关闭）
├── reply (长文本) - 管理员回复
├── replied_at (时间) - 回复时间
├── replied_by (UUID) - 回复人ID
├── ip_address (文本) - IP地址
├── user_agent (长文本) - 浏览器信息
├── created_at (时间) - 创建时间
└── updated_at (时间) - 更新时间
```

### message_subjects 表（留言主题）

```
message_subjects
├── id (整数) - 主题ID
├── name (文本) - 主题名称
├── description (文本) - 描述
├── is_active (布尔) - 是否启用
├── display_order (整数) - 显示顺序
└── created_at (时间) - 创建时间
```

---

## 🔒 权限设置（RLS）

已自动配置以下权限：

**messages 表：**
- ✅ 所有人可以插入留言（包括匿名用户）
- ✅ 所有人可以查看留言
- ✅ 用户可以修改自己的留言

**message_subjects 表：**
- ✅ 所有人可以查看主题列表

---

## 🎯 默认主题数据

创建完成后，`message_subjects` 表会包含：

1. 参观咨询
2. 文化交流
3. 活动建议
4. 投诉建议
5. 合作洽谈
6. 其他

---

## ❓ 常见问题

### Q: 执行 SQL 时报错怎么办？

**A:** 检查：
1. 是否已登录 Supabase
2. 是否选择了正确的项目
3. 尝试分段执行 SQL（每次只执行一个 CREATE TABLE）

### Q: 表创建成功但没有数据？

**A:** 需要单独执行 INSERT 语句：
```sql
INSERT INTO message_subjects (name, description, display_order) VALUES
    ('参观咨询', '关于参观时间、门票等咨询', 1);
```

### Q: 前端提交留言失败？

**A:** 检查：
1. RLS 策略是否正确设置
2. 浏览器控制台是否有错误信息
3. Supabase API 密钥是否正确

---

## 🎉 完成！

创建成功后，你可以：

1. ✅ 在 Table Editor 中查看和管理留言数据
2. ✅ 在前端页面 http://localhost:8000/messages.html 提交留言
3. ✅ 实时看到数据保存到 Supabase
4. ✅ 手动回复用户留言

---

**推荐使用方法一（SQL Editor），只需复制粘贴一次即可完成所有配置！**
