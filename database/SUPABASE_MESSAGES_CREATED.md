# ✅ Supabase 在线留言系统数据库创建完成

> **创建时间**: 2025-11-23  
> **数据库**: Supabase (项目ID: lxwkojcsyvwqbzmbxbpp)  
> **项目名称**: dunhuang

---

## 📊 已创建的数据表

### 1. **messages** - 在线留言表（核心表）
- **字段数**: 20个
- **已有数据**: 0条（待用户留言）
- **RLS状态**: ✅ 已启用
- **主要功能**:
  - 用户在线留言反馈
  - 管理员回复管理
  - 留言状态追踪
  - 支持匿名和登录用户

**完整字段列表**:
| 字段名 | 类型 | 说明 | 默认值 |
|--------|------|------|--------|
| id | UUID | 留言ID（主键） | 自动生成 |
| user_id | UUID | 用户ID（关联auth.users） | NULL（可选） |
| name | VARCHAR(100) | 留言者姓名 | - |
| email | VARCHAR(255) | 邮箱地址 | - |
| phone | VARCHAR(20) | 联系电话 | NULL（可选） |
| subject | VARCHAR(200) | 留言主题 | NULL |
| content | TEXT | 留言内容 | NULL |
| message_type | VARCHAR(50) | 留言类型 | '其他' |
| status | VARCHAR(20) | 处理状态 | '待处理' |
| priority | VARCHAR(20) | 优先级 | '中' |
| reply | TEXT | 管理员回复 | NULL |
| replied_by | VARCHAR(100) | 回复人 | NULL |
| replied_at | TIMESTAMP | 回复时间 | NULL |
| is_public | BOOLEAN | 是否公开显示 | false |
| rating | INTEGER | 满意度评分（1-5星） | NULL |
| attachment_url | TEXT | 附件URL | NULL |
| ip_address | VARCHAR(50) | IP地址 | NULL |
| user_agent | TEXT | 浏览器信息 | NULL |
| created_at | TIMESTAMP | 创建时间 | NOW() |
| updated_at | TIMESTAMP | 更新时间 | NOW() |

**状态说明**:
- `待处理` - 新提交的留言，等待处理
- `已回复` - 管理员已回复
- `已关闭` - 留言已处理完成

**留言类型**:
- 参观咨询
- 预约问题
- 建议反馈
- 投诉举报
- 表扬感谢
- 其他

---

### 2. **message_subjects** - 留言主题分类表
- **字段数**: 6个
- **已有数据**: 6个预设主题
- **RLS状态**: ✅ 已启用
- **主要功能**:
  - 管理留言主题分类
  - 提供下拉选择选项
  - 支持主题排序

**字段列表**:
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | SERIAL | 主题ID（主键） |
| name | VARCHAR(100) | 主题名称（唯一） |
| description | TEXT | 主题描述 |
| is_active | BOOLEAN | 是否启用 |
| display_order | INTEGER | 显示顺序 |
| created_at | TIMESTAMP | 创建时间 |

**预设主题数据**:
| ID | 主题名称 | 描述 | 排序 |
|----|----------|------|------|
| 1 | 参观咨询 | 关于参观时间、门票等咨询 | 1 |
| 2 | 文化交流 | 敦煌文化相关交流讨论 | 2 |
| 3 | 活动建议 | 对展览活动的建议 | 3 |
| 4 | 投诉建议 | 对服务或设施的投诉建议 | 4 |
| 5 | 合作洽谈 | 商务合作、学术合作等 | 5 |
| 6 | 其他 | 其他类型的留言 | 99 |

---

## 🔒 安全策略 (RLS - Row Level Security)

### messages（留言表）策略

#### ✅ 插入策略
- **策略名**: `anyone_can_insert_messages`
- **权限**: 所有人（包括匿名用户）
- **说明**: 任何人都可以提交留言

#### ✅ 查询策略（已登录用户）
- **策略名**: `users_can_view_own_messages`
- **权限**: 已登录用户
- **条件**: 只能查看自己提交的留言
- **说明**: 用户ID匹配

#### ✅ 查询策略（公开留言）
- **策略名**: `anonymous_can_view_public_messages`
- **权限**: 所有人
- **条件**: 只能查看公开的留言（is_public = true）
- **说明**: 用于展示公开的留言反馈

#### ✅ 更新策略
- **策略名**: `users_can_update_own_messages`
- **权限**: 已登录用户
- **条件**: 
  - 用户ID匹配
  - 留言状态为"待处理"
- **说明**: 用户只能修改自己未被回复的留言

#### ✅ 删除策略
- **策略名**: `users_can_delete_own_messages`
- **权限**: 已登录用户
- **条件**: 
  - 用户ID匹配
  - 留言状态为"待处理"
- **说明**: 用户只能删除自己未被回复的留言

### message_subjects（主题表）策略

#### ✅ 查询策略
- **策略名**: `anyone_can_view_message_subjects`
- **权限**: 所有人
- **条件**: 只能查看已启用的主题（is_active = true）

---

## 🔧 自动化功能

### 触发器 (Triggers)

#### 1. 自动更新时间戳
- **触发器名**: `trigger_messages_updated_at`
- **函数名**: `update_messages_updated_at()`
- **触发时机**: 每次UPDATE操作之前
- **功能**: 自动更新 `updated_at` 字段为当前时间

---

## 🔍 索引优化

已创建的索引，提升查询性能：

1. **idx_messages_user_id** - 用户ID索引（快速查询用户的留言）
2. **idx_messages_email** - 邮箱索引（通过邮箱查询留言）
3. **idx_messages_status** - 状态索引（按状态筛选）
4. **idx_messages_created_at** - 创建时间索引（降序，最新的在前）

---

## 📈 统计视图

### message_statistics - 留言统计视图

**功能**: 提供实时的留言统计数据

**统计字段**:
| 字段名 | 说明 |
|--------|------|
| total_messages | 总留言数 |
| pending_messages | 待处理留言数 |
| replied_messages | 已回复留言数 |
| closed_messages | 已关闭留言数 |
| today_messages | 今日新增留言数 |
| week_messages | 本周新增留言数 |
| month_messages | 本月新增留言数 |

**使用示例**:
```javascript
const { data, error } = await supabase
  .from('message_statistics')
  .select('*')
  .single();

console.log('总留言数:', data.total_messages);
console.log('待处理:', data.pending_messages);
```

---

## 🎯 使用示例

### 1. 查询留言主题列表
```javascript
const { data: subjects, error } = await supabase
  .from('message_subjects')
  .select('*')
  .eq('is_active', true)
  .order('display_order');
```

### 2. 提交留言（匿名用户）
```javascript
const { data, error } = await supabase
  .from('messages')
  .insert({
    name: '张三',
    email: 'zhangsan@example.com',
    phone: '13800138000',
    subject: '参观咨询',
    content: '请问莫高窟的开放时间是什么时候？',
    message_type: '参观咨询',
    ip_address: '127.0.0.1'
  });
```

### 3. 提交留言（已登录用户）
```javascript
const { data: { user } } = await supabase.auth.getUser();

const { data, error } = await supabase
  .from('messages')
  .insert({
    user_id: user.id,
    name: user.user_metadata.full_name || '匿名用户',
    email: user.email,
    subject: '文化交流',
    content: '敦煌壁画的艺术风格真是令人惊叹！',
    message_type: '文化交流'
  });
```

### 4. 查询用户自己的留言
```javascript
const { data: { user } } = await supabase.auth.getUser();

const { data, error } = await supabase
  .from('messages')
  .select('*')
  .eq('user_id', user.id)
  .order('created_at', { ascending: false });
```

### 5. 查询公开的留言（展示墙）
```javascript
const { data, error } = await supabase
  .from('messages')
  .select('name, subject, content, created_at, rating')
  .eq('is_public', true)
  .order('created_at', { ascending: false })
  .limit(10);
```

### 6. 管理员回复留言（需要管理员权限）
```javascript
const { data, error } = await supabase
  .from('messages')
  .update({
    reply: '感谢您的咨询！莫高窟开放时间为每天9:00-17:00...',
    replied_by: '管理员',
    replied_at: new Date().toISOString(),
    status: '已回复'
  })
  .eq('id', messageId);
```

### 7. 用户更新自己的留言
```javascript
const { data, error } = await supabase
  .from('messages')
  .update({
    content: '更新后的留言内容...'
  })
  .eq('id', messageId)
  .eq('status', '待处理'); // 只有待处理状态才能更新
```

### 8. 查询留言统计
```javascript
const { data, error } = await supabase
  .from('message_statistics')
  .select('*')
  .single();

console.log('统计数据:', data);
```

---

## 📝 数据验证

### 评分约束
- `rating >= 1 AND rating <= 5` - 评分必须在1-5星之间

### 必填字段
- `name` - 留言者姓名（必填）
- `email` - 邮箱地址（必填）

### 可选字段
- `phone` - 联系电话
- `subject` - 留言主题
- `content` - 留言内容
- `user_id` - 用户ID（登录用户自动关联）

---

## 🚀 前端集成指南

### 在线留言页面需要实现的功能

#### 1. 留言表单
- 姓名输入框（必填）
- 邮箱输入框（必填）
- 电话输入框（可选）
- 主题下拉选择（从 `message_subjects` 表获取）
- 留言内容文本域（必填）
- 满意度评分（1-5星）
- 提交按钮

#### 2. 我的留言（需登录）
- 显示用户自己的所有留言
- 显示回复状态
- 未回复的留言可以编辑/删除

#### 3. 留言墙（可选）
- 展示公开的优质留言
- 按时间倒序排列
- 显示评分和回复

---

## 💡 扩展建议

### 可以添加的功能

1. **邮件通知**
   - 留言提交后发送确认邮件
   - 管理员回复后发送通知邮件

2. **附件上传**
   - 支持图片附件
   - 使用Supabase Storage

3. **留言审核**
   - 添加审核状态字段
   - 敏感词过滤

4. **数据分析**
   - 留言趋势图表
   - 主题分布统计
   - 满意度分析

5. **管理后台**
   - 留言列表管理
   - 批量回复
   - 数据导出

---

## 📞 相关文件

**配置文件**:
- `config/supabase.js` - Supabase连接配置

**SQL脚本**:
- `database/messages_table.sql` - 完整SQL脚本

**前端页面**:
- `messages.html` - 在线留言页面（待集成）

---

## ✨ 总结

✅ **messages表** - 在线留言主表已创建  
✅ **message_subjects表** - 6个主题分类已导入  
✅ **触发器** - 自动更新时间戳功能就绪  
✅ **索引** - 4个性能优化索引已创建  
✅ **RLS策略** - 6个安全策略已配置  
✅ **统计视图** - 留言统计视图已创建  

**在线留言系统已完全就绪，可以开始前端集成！** 🎉

---

## 🔗 相关文档

- [门票预约系统文档](./SUPABASE_TICKET_SYSTEM_CREATED.md)
- [Supabase配置文档](../SUPABASE_CONFIGURATION.md)
