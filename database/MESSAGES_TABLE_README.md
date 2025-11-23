# 在线留言数据表说明

## 📊 数据表结构

### 主表：messages（留言表）

| 字段名 | 类型 | 说明 | 必填 |
|--------|------|------|------|
| id | UUID | 留言ID（主键） | 自动生成 |
| user_id | UUID | 用户ID（外键） | 否 |
| name | VARCHAR(100) | 留言者姓名 | ✅ |
| phone | VARCHAR(20) | 联系电话 | 否 |
| email | VARCHAR(255) | 邮箱地址 | 否 |
| subject | VARCHAR(200) | 留言主题 | ✅ |
| content | TEXT | 留言内容 | ✅ |
| status | VARCHAR(20) | 处理状态 | 默认"待处理" |
| reply | TEXT | 管理员回复 | 否 |
| replied_at | TIMESTAMP | 回复时间 | 否 |
| replied_by | UUID | 回复人ID | 否 |
| ip_address | VARCHAR(50) | IP地址 | 否 |
| user_agent | TEXT | 浏览器信息 | 否 |
| created_at | TIMESTAMP | 创建时间 | 自动生成 |
| updated_at | TIMESTAMP | 更新时间 | 自动更新 |

### 辅助表：message_subjects（留言主题分类表）

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | SERIAL | 主题ID |
| name | VARCHAR(100) | 主题名称 |
| description | TEXT | 主题描述 |
| is_active | BOOLEAN | 是否启用 |
| display_order | INTEGER | 显示顺序 |
| created_at | TIMESTAMP | 创建时间 |

## 🔧 安装步骤

### 方法1：在 Supabase Dashboard 执行

1. 登录 Supabase Dashboard：https://supabase.com/dashboard
2. 选择你的项目
3. 点击左侧菜单 **SQL Editor**
4. 点击 **New Query**
5. 复制 `messages_table.sql` 文件的全部内容
6. 粘贴到编辑器中
7. 点击 **Run** 执行

### 方法2：使用 Supabase CLI

```bash
# 在项目根目录执行
supabase db push
```

## 📝 默认主题分类

系统已预设以下留言主题：

1. **参观咨询** - 关于参观时间、门票等咨询
2. **文化交流** - 敦煌文化相关交流讨论
3. **活动建议** - 对展览活动的建议
4. **投诉建议** - 对服务或设施的投诉建议
5. **合作洽谈** - 商务合作、学术合作等
6. **其他** - 其他类型的留言

## 🔒 安全策略（RLS）

已配置以下安全策略：

- ✅ 所有人（包括匿名）可以提交留言
- ✅ 用户可以查看自己的留言
- ✅ 用户可以编辑/删除自己未被回复的留言
- ✅ 自动记录提交者信息（IP、浏览器）

## 📊 留言状态

- **待处理** - 新提交的留言，等待管理员处理
- **已回复** - 管理员已回复
- **已关闭** - 留言已关闭，不再处理

## 🎯 使用示例

### 1. 提交留言

```javascript
// 使用 Supabase 客户端提交留言
const result = await supabaseDB.insert('messages', {
    name: '张三',
    phone: '13800138000',
    email: 'zhangsan@example.com',
    subject: '参观咨询',
    content: '请问莫高窟的开放时间是什么时候？',
    user_id: currentUser?.id || null,
    ip_address: userIP,
    user_agent: navigator.userAgent
});
```

### 2. 查询留言主题

```javascript
// 获取所有可用主题
const subjects = await supabaseDB.select('message_subjects', '*', { 
    is_active: true 
});
```

### 3. 查询我的留言

```javascript
// 查询当前用户的留言
const myMessages = await supabaseDB.select('messages', '*', { 
    user_id: currentUser.id 
});
```

### 4. 查看留言统计

```javascript
// 查询留言统计信息
const stats = await supabaseDB.select('message_statistics', '*');
```

## 🔍 查询示例

### 查看所有待处理的留言

```sql
SELECT * FROM messages 
WHERE status = '待处理' 
ORDER BY created_at DESC;
```

### 查看某用户的所有留言

```sql
SELECT * FROM messages 
WHERE user_id = 'user-uuid-here' 
ORDER BY created_at DESC;
```

### 查看今天的留言数量

```sql
SELECT COUNT(*) FROM messages 
WHERE created_at >= CURRENT_DATE;
```

## 🛠️ 管理员功能

### 回复留言

```sql
UPDATE messages 
SET 
    reply = '感谢您的咨询！莫高窟开放时间为...',
    status = '已回复',
    replied_at = NOW(),
    replied_by = 'admin-user-id'
WHERE id = 'message-id';
```

### 关闭留言

```sql
UPDATE messages 
SET status = '已关闭' 
WHERE id = 'message-id';
```

## 📈 性能优化

- ✅ 已创建索引：user_id, email, status, created_at
- ✅ 自动更新 updated_at 字段
- ✅ 使用 UUID 作为主键
- ✅ 启用 RLS 保护数据安全

## ⚠️ 注意事项

1. 留言内容会被保存，建议定期清理过期数据
2. IP 和浏览器信息仅用于安全审计
3. 已启用 RLS，确保数据安全
4. 建议配置邮件通知功能，及时处理留言

## 🎨 前端集成

前端示例代码已创建在 `messages.html` 中，包含：
- 留言表单
- 主题选择下拉框
- 表单验证
- 提交确认
- 我的留言列表

## 📞 技术支持

如有问题，请查看：
- Supabase 官方文档：https://supabase.com/docs
- 项目 GitHub Issues
