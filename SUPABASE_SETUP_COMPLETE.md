# ✅ Supabase 完整配置指南

## 📊 你的 Supabase 配置信息

```javascript
Project URL: https://lxwkojcsyvwqbzmbxbpp.supabase.co
API Key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**✅ 配置文件已更新：** `config/supabase.js`

---

## 🚀 快速开始：3 步完成设置

### 步骤 1：在 Supabase 中创建数据表 ⭐ **重要**

#### 方法 A：使用 SQL Editor（推荐）

1. **打开 Supabase Dashboard**
   ```
   https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp
   ```

2. **进入 SQL Editor**
   - 点击左侧菜单 **SQL Editor**
   - 点击 **New query** 按钮

3. **执行建表 SQL**
   - 打开文件：`database/messages_table.sql`
   - 复制全部内容（Ctrl+A → Ctrl+C）
   - 粘贴到 SQL Editor（Ctrl+V）
   - 点击 **RUN** 或按 `Ctrl+Enter`
   - 看到 ✅ **Success. No rows returned** 即成功

#### 方法 B：使用 Table Editor（手动创建）

详见文档：`database/CREATE_MESSAGES_IN_SUPABASE.md`

---

### 步骤 2：配置邮箱验证设置

**关闭邮箱验证**（让用户注册后直接登录）：

1. 访问：https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/auth/providers
2. 点击 **Email** 提供商
3. 找到 **"Confirm email"** 选项
4. **取消勾选** "Confirm email"
5. 点击 **Save** 保存

---

### 步骤 3：测试配置

1. **测试配置连接**
   ```
   http://localhost:8000/supabase-config-check.html
   ```
   - 点击 "🧪 测试连接" 按钮
   - 点击 "🔐 测试认证" 按钮
   - 点击 "💾 测试数据库" 按钮
   - 点击 "🔍 检查所有表" 按钮

2. **测试留言功能**
   ```
   http://localhost:8000/messages.html
   ```
   - 填写表单提交留言
   - 查看是否成功

3. **测试用户注册/登录**
   ```
   http://localhost:8000/login.html
   ```
   - 注册新用户
   - 登录测试

---

## 📊 数据表结构

执行 SQL 后会创建以下数据表：

### 1. **messages** 表（在线留言）
- `id` - 留言ID
- `user_id` - 用户ID（可选，未登录用户为 NULL）
- `name` - 姓名 ⭐ 必填
- `phone` - 电话
- `email` - 邮箱
- `subject` - 主题 ⭐ 必填
- `content` - 留言内容 ⭐ 必填
- `status` - 状态（待处理/已回复/已关闭）
- `reply` - 管理员回复
- `ip_address` - IP地址
- `created_at` - 创建时间
- `updated_at` - 更新时间

### 2. **message_subjects** 表（留言主题）
预设 6 个主题分类：
1. 参观咨询
2. 文化交流
3. 活动建议
4. 投诉建议
5. 合作洽谈
6. 其他

### 3. **users** 表（应该已存在）
用户信息表，用于存储注册用户的扩展信息。

---

## 🔐 安全策略（RLS）

已配置的安全策略：

### messages 表
- ✅ 所有人可以插入留言（包括匿名用户）
- ✅ 用户可以查看自己的留言
- ✅ 用户可以更新/删除未回复的留言

### message_subjects 表
- ✅ 所有人可以查看激活的主题列表

---

## 📁 项目文件清单

### 配置文件
- ✅ `config/supabase.js` - Supabase 配置（已更新）

### 数据库脚本
- ✅ `database/messages_table.sql` - 留言表创建脚本

### 前端页面
- ✅ `index.html` - 首页
- ✅ `login.html` - 登录/注册页面
- ✅ `profile.html` - 个人中心
- ✅ `messages.html` - 在线留言页面
- ✅ `supabase-config-check.html` - 配置检查工具

### 文档
- ✅ `SUPABASE_CONFIGURATION.md` - 完整配置文档
- ✅ `database/QUICK_CREATE_GUIDE.md` - 快速创建指南
- ✅ `database/CREATE_MESSAGES_IN_SUPABASE.md` - 详细创建指南

---

## 🎯 下一步操作

### 立即执行（必须）：

1. **创建数据表** ⭐ 最重要
   - 打开 Supabase Dashboard
   - 进入 SQL Editor
   - 执行 `database/messages_table.sql`

2. **关闭邮箱验证** ⭐ 重要
   - 在 Authentication 设置中关闭邮箱验证
   - 让用户注册后直接登录

3. **测试功能**
   - 访问配置检查工具
   - 测试所有功能

### 可选操作：

1. 自定义留言主题
2. 设置管理员账号
3. 配置邮件通知
4. 添加更多数据表

---

## 🆘 常见问题

### Q1: 执行 SQL 后显示错误？
**A:** 确保你在正确的项目中执行，检查 Project URL 是否匹配。

### Q2: 用户注册后无法登录？
**A:** 检查是否关闭了邮箱验证功能（步骤 2）。

### Q3: 留言提交失败？
**A:** 确保 messages 表已创建，检查 RLS 策略是否正确。

### Q4: 配置检查工具显示连接失败？
**A:** 
- 检查 `config/supabase.js` 中的 URL 和 Key 是否正确
- 刷新页面重试

---

## 📞 获取帮助

如果遇到问题：
1. 查看浏览器控制台（F12）的错误信息
2. 使用配置检查工具诊断问题
3. 查看 Supabase Dashboard 的日志

---

## ✅ 配置完成检查清单

- [ ] Supabase 配置文件已更新
- [ ] messages 表已创建
- [ ] message_subjects 表已创建
- [ ] 邮箱验证已关闭
- [ ] 配置检查工具测试通过
- [ ] 留言功能测试通过
- [ ] 用户注册/登录测试通过

---

**配置时间：** 2025-11-22  
**项目名称：** 敦煌文化展示网站  
**Supabase 项目：** lxwkojcsyvwqbzmbxbpp
