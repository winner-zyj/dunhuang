# ⚡ 快速 SQL 执行指南

## 🎯 一分钟创建门票预约系统数据表

### 步骤 1：打开 Supabase SQL Editor

**直接访问：**
```
https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/sql
```

或者：
1. 访问 https://supabase.com/dashboard
2. 选择项目 `lxwkojcsyvwqbzmbxbpp`
3. 点击左侧菜单 **SQL Editor**

---

### 步骤 2：创建新查询

点击右上角的 **New query** 按钮

---

### 步骤 3：复制粘贴 SQL

1. 打开文件：`database/ticket_reservation_system.sql`
2. 全选（Ctrl+A）
3. 复制（Ctrl+C）
4. 粘贴到 SQL Editor（Ctrl+V）

---

### 步骤 4：执行 SQL

点击右下角 **RUN** 按钮（或按 Ctrl+Enter）

---

### 步骤 5：验证成功

看到以下信息表示成功：

```
========================================
✅ 门票预约系统数据表创建完成！
========================================
已创建的表:
  ✓ ticket_prices (票价配置表)
  ✓ visit_time_slots (参观时段配置表)
  ✓ reservations (预约订单表)
  ✓ daily_reservation_stats (每日统计表)
  ✓ reservation_reviews (评价反馈表)

已创建的视图:
  ✓ v_reservation_statistics (预约统计)
  ✓ v_today_reservations (今日预约)

已创建的功能:
  ✓ 自动生成订单号
  ✓ 自动生成验证码
  ✓ 自动计算价格
  ✓ RLS 安全策略

默认数据:
  ✓ 10种票价配置
  ✓ 3个参观时段
  ✓ 3条测试订单
========================================
```

---

## ✅ 验证数据表

### 方法 1：在 Table Editor 中查看

访问：
```
https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/editor
```

应该看到以下新表：
- `ticket_prices` - 10条记录
- `visit_time_slots` - 3条记录
- `reservations` - 3条测试记录
- `daily_reservation_stats` - 空表
- `reservation_reviews` - 空表

---

### 方法 2：运行查询验证

在 SQL Editor 中执行：

```sql
-- 查看票价列表
SELECT * FROM ticket_prices ORDER BY display_order;

-- 查看参观时段
SELECT * FROM visit_time_slots ORDER BY display_order;

-- 查看预约订单
SELECT order_number, visitor_name, visit_date, total_price 
FROM reservations;
```

---

## 🎫 默认数据说明

### 票价（10种）

执行 SQL 后会自动插入以下票价：

1. 旺季成人票 - ¥238
2. 旺季学生票 - ¥119
3. 旺季老人票 - ¥119
4. 旺季儿童票 - 免费
5. 淡季成人票 - ¥140
6. 淡季学生票 - ¥70
7. 淡季老人票 - ¥70
8. 淡季儿童票 - 免费
9. 军人优惠票 - 免费
10. 残疾人优惠票 - 免费

### 时段（3个）

1. 上午场（9:00-12:00）- 最多800人
2. 下午场（14:00-17:00）- 最多800人
3. 全天（9:00-17:00）- 最多1000人

### 测试订单（3条）

用于测试的示例订单数据

---

## 🚀 下一步

### 1. 测试预约页面

访问：
```
http://localhost:8000/reservation.html
```

### 2. 提交测试预约

1. 选择日期和时段
2. 选择票种
3. 填写信息
4. 提交预约

### 3. 查看新订单

在 Supabase Table Editor 中查看 `reservations` 表，应该能看到新订单。

---

## 🔧 常见问题

### Q: 执行 SQL 时报错？

**可能原因：**
1. 表已存在 - 删除现有表后重新执行
2. 权限不足 - 确认你是项目管理员
3. 网络问题 - 刷新页面重试

**解决方法：**
```sql
-- 删除现有表（谨慎操作！）
DROP TABLE IF EXISTS reservation_reviews CASCADE;
DROP TABLE IF EXISTS daily_reservation_stats CASCADE;
DROP TABLE IF EXISTS reservations CASCADE;
DROP TABLE IF EXISTS visit_time_slots CASCADE;
DROP TABLE IF EXISTS ticket_prices CASCADE;

-- 然后重新执行完整的 SQL 脚本
```

---

### Q: 如何清空测试数据？

```sql
-- 只删除订单数据，保留配置
DELETE FROM reservations;
```

---

### Q: 如何修改票价？

```sql
-- 方法 1：在 Table Editor 中手动修改

-- 方法 2：用 SQL 更新
UPDATE ticket_prices 
SET price = 200.00 
WHERE ticket_type = '旺季成人票';
```

---

### Q: 如何添加新票种？

```sql
INSERT INTO ticket_prices (
    ticket_type, season_type, visitor_type, 
    price, description, display_order
) VALUES (
    '特价票', '全年', '特殊优惠', 
    99.00, '特定活动期间的优惠票', 11
);
```

---

## 📊 SQL 文件内容

`ticket_reservation_system.sql` 包含：

1. **5个数据表**
   - ticket_prices
   - visit_time_slots
   - reservations
   - daily_reservation_stats
   - reservation_reviews

2. **自动化函数**
   - generate_order_number() - 生成订单号
   - generate_verification_code() - 生成验证码
   - auto_generate_order_info() - 自动填充订单信息

3. **触发器**
   - 自动更新 updated_at 字段
   - 自动生成订单号和验证码
   - 自动计算价格

4. **安全策略（RLS）**
   - 查询权限控制
   - 插入权限控制
   - 更新权限控制

5. **视图**
   - v_reservation_statistics - 预约统计
   - v_today_reservations - 今日预约

6. **默认数据**
   - 10种票价
   - 3个时段
   - 3条测试订单

---

## ✅ 执行检查清单

执行 SQL 后，确认以下内容：

- [ ] 5个表已创建
- [ ] 2个视图已创建
- [ ] 3个函数已创建
- [ ] RLS 策略已启用
- [ ] 10种票价已插入
- [ ] 3个时段已插入
- [ ] 3条测试订单已插入（可选）
- [ ] 在 Table Editor 中可以看到所有表
- [ ] 预约页面可以加载票价和时段

---

**执行时间：** 约 30 秒  
**SQL 文件：** `database/ticket_reservation_system.sql`  
**文件大小：** 约 20KB  
**总行数：** 约 600 行
