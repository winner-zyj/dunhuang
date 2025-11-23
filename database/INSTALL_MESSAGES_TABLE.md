# 在线留言表安装指南

## 🚀 快速安装（5分钟完成）

### 步骤 1：登录 Supabase Dashboard

1. 访问：https://supabase.com/dashboard
2. 登录你的账号
3. 选择项目：`lxwkojcsyvwqbzmbxbpp`

### 步骤 2：执行 SQL 脚本

1. 点击左侧菜单 **SQL Editor** (SQL编辑器)
2. 点击右上角 **New Query** (新建查询)
3. 打开文件 `database/messages_table.sql`
4. 复制全部内容
5. 粘贴到 SQL 编辑器中
6. 点击右下角 **Run** (运行) 按钮

### 步骤 3：验证安装

执行以下 SQL 验证：

```sql
-- 查看 messages 表
SELECT * FROM messages LIMIT 5;

-- 查看 message_subjects 表
SELECT * FROM message_subjects;

-- 查看统计视图
SELECT * FROM message_statistics;
```

如果都能正常返回结果，说明安装成功！✅

## 📊 安装后检查清单

- [ ] `messages` 表已创建
- [ ] `message_subjects` 表已创建并包含6个默认主题
- [ ] 索引已创建（user_id, email, status, created_at）
- [ ] 触发器已创建（自动更新 updated_at）
- [ ] RLS 策略已启用
- [ ] 测试数据已插入（3条示例留言）

## 🎯 测试功能

### 1. 测试提交留言

访问：http://localhost:8000/messages.html

填写表单并提交，应该能成功保存到数据库。

### 2. 在 Supabase 中查看数据

1. 进入 **Table Editor** (表编辑器)
2. 选择 `messages` 表
3. 应该能看到刚才提交的留言

### 3. 测试我的留言功能

1. 先登录账号
2. 再次访问留言页面
3. 表单会自动填充姓名和邮箱
4. 提交后能在页面下方看到"我的留言"列表

## 📝 默认主题说明

安装后会自动创建以下主题：

| 序号 | 主题名称 | 说明 |
|------|----------|------|
| 1 | 参观咨询 | 关于参观时间、门票等咨询 |
| 2 | 文化交流 | 敦煌文化相关交流讨论 |
| 3 | 活动建议 | 对展览活动的建议 |
| 4 | 投诉建议 | 对服务或设施的投诉建议 |
| 5 | 合作洽谈 | 商务合作、学术合作等 |
| 6 | 其他 | 其他类型的留言 |

## 🔧 修改主题

如需添加或修改主题，执行：

```sql
-- 添加新主题
INSERT INTO message_subjects (name, description, display_order)
VALUES ('新主题', '主题描述', 10);

-- 修改主题
UPDATE message_subjects
SET description = '新的描述'
WHERE name = '参观咨询';

-- 禁用主题
UPDATE message_subjects
SET is_active = false
WHERE name = '其他';
```

## 🔒 权限说明

### 匿名用户可以：
- ✅ 提交留言
- ✅ 查看留言主题列表

### 登录用户可以：
- ✅ 提交留言
- ✅ 查看自己的留言
- ✅ 编辑未回复的留言
- ✅ 删除未回复的留言

### 管理员需要：
- 📝 手动回复留言（需要创建管理后台）
- 📝 修改留言状态
- 📝 查看所有留言

## ⚠️ 常见问题

### Q1: 提交留言失败，显示权限错误
**A:** 检查 RLS 策略是否正确启用：
```sql
-- 查看策略
SELECT * FROM pg_policies WHERE tablename = 'messages';
```

### Q2: 找不到留言主题
**A:** 检查主题表数据：
```sql
SELECT * FROM message_subjects WHERE is_active = true;
```

### Q3: 已登录用户看不到"我的留言"
**A:** 检查：
1. 用户是否真的登录（查看浏览器控制台）
2. user_id 是否正确保存
3. RLS 策略是否允许查询

## 📈 后续优化建议

### 1. 添加邮件通知
收到新留言时自动发送邮件给管理员

### 2. 添加管理后台
创建管理页面用于：
- 查看所有留言
- 回复留言
- 统计分析

### 3. 添加留言评分
让用户对回复进行评分

### 4. 添加附件上传
允许用户上传图片或文件

## 🎨 前端页面

已创建的页面：
- `messages.html` - 在线留言表单和我的留言列表
- 已集成到导航栏

## 📞 需要帮助？

如遇到问题：
1. 检查 Supabase 控制台的错误日志
2. 查看浏览器开发者工具的 Console 选项卡
3. 确认 SQL 脚本完整执行
4. 检查网络连接和 API 密钥

## ✨ 完成！

现在你可以：
1. 访问 http://localhost:8000/messages.html
2. 填写并提交留言
3. 在 Supabase Dashboard 中查看数据
4. 享受完整的在线留言功能！
