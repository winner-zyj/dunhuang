# 🎫 门票预约系统 - 完整说明文档

## 📊 系统概述

完整的门票预约管理系统，包含票价配置、时段管理、订单处理、支付管理、入园核验、评价反馈等功能。

---

## 🗂️ 数据表结构

### 1. **ticket_prices** - 票价配置表

| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键 |
| ticket_type | VARCHAR | 票种类型（如：旺季成人票） |
| season_type | VARCHAR | 季节类型（旺季/淡季） |
| visitor_type | VARCHAR | 游客类型（成人/学生/老人等） |
| price | DECIMAL | 价格 |
| description | TEXT | 描述 |
| conditions | TEXT | 使用条件 |
| discount_rate | DECIMAL | 折扣率（0-100） |
| is_active | BOOLEAN | 是否启用 |

**默认数据：** 10种票价配置
- 旺季成人票：¥238
- 旺季学生票：¥119
- 淡季成人票：¥140
- 淡季学生票：¥70
- 军人/残疾人：免费

---

### 2. **visit_time_slots** - 参观时段配置表

| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键 |
| time_slot | VARCHAR | 时段名称 |
| start_time | TIME | 开始时间 |
| end_time | TIME | 结束时间 |
| max_visitors | INTEGER | 最大接待人数 |

**默认时段：**
- 上午场（9:00-12:00）- 最多800人
- 下午场（14:00-17:00）- 最多800人
- 全天（9:00-17:00）- 最多1000人

---

### 3. **reservations** - 预约订单表（核心表）

#### 基本信息
- `order_number` - 订单号（自动生成，格式：DH+日期+随机数）
- `user_id` - 用户ID（可选，支持匿名预约）
- `visitor_name` - 游客姓名
- `visitor_phone` - 游客电话
- `visitor_email` - 游客邮箱
- `id_card` - 身份证号

#### 参观信息
- `visit_date` - 参观日期
- `visit_time_slot_id` - 参观时段ID
- `visit_time` - 参观时段名称
- `ticket_type` - 票种类型

#### 票务信息
- `adult_count` - 成人票数量
- `student_count` - 学生票数量
- `child_count` - 儿童票数量
- `senior_count` - 老人票数量
- `ticket_quantity` - 总票数
- `unit_price` - 单价
- `total_price` - 总价
- `discount_amount` - 优惠金额
- `final_price` - 最终支付金额（自动计算）

#### 团队信息
- `is_group` - 是否团队
- `group_type` - 团队类型
- `group_size` - 团队人数
- `group_name` - 团队名称

#### 附加服务
- `need_guide` - 是否需要导游
- `guide_language` - 导游语言
- `need_wheelchair` - 是否需要轮椅
- `need_audio_guide` - 是否需要语音导览
- `special_requirements` - 特殊需求

#### 支付信息
- `payment_status` - 支付状态（待支付/已支付/已退款）
- `payment_method` - 支付方式
- `payment_time` - 支付时间
- `transaction_id` - 交易流水号

#### 订单状态
- `reservation_status` - 预约状态（待确认/已确认/已完成/已取消/已过期）
- `verification_code` - 6位验证码（自动生成）
- `qr_code` - 二维码数据
- `check_in_status` - 入园状态（未入园/已入园/已出园）
- `check_in_time` - 实际入园时间

#### 取消/退款信息
- `is_cancelled` - 是否取消
- `cancel_time` - 取消时间
- `cancel_reason` - 取消原因
- `refund_status` - 退款状态
- `refund_amount` - 退款金额
- `refund_time` - 退款时间

---

### 4. **daily_reservation_stats** - 每日统计表

实时统计每日的预约数据：
- 总预约数
- 总访客数
- 总收入
- 已确认/已支付/已取消/已入园数量
- 容量占用率

---

### 5. **reservation_reviews** - 预约评价表

游客对参观体验的评价：
- 综合评分（1-5星）
- 服务评分
- 设施评分
- 导游评分
- 评价内容
- 评价照片
- 管理员回复

---

## 🚀 核心功能

### 1. **自动化功能**

#### 订单号自动生成
```sql
格式：DH + YYYYMMDD + 4位随机数
示例：DH20251122

1234
```

#### 验证码自动生成
```sql
格式：6位数字
示例：123456
用途：现场核验身份
```

#### 价格自动计算
```sql
最终价格 = 总价 - 优惠金额
自动在插入订单时计算
```

---

### 2. **安全策略（RLS）**

✅ **票价表**
- 所有人可查看激活的票价

✅ **时段表**
- 所有人可查看可用时段

✅ **预约表**
- 所有人可创建预约
- 已登录用户可查看自己的预约
- 未登录用户可通过手机号查询（需验证码）
- 用户只能修改未支付的订单

✅ **评价表**
- 所有人可查看公开的已审核评价
- 已登录用户可创建评价

---

### 3. **数据约束**

- ✅ 参观日期必须是今天或未来
- ✅ 票数必须大于0
- ✅ 价格不能为负数
- ✅ 评分必须在1-5之间

---

## 📋 使用流程

### 步骤 1：在 Supabase 中创建表

1. **打开 Supabase SQL Editor**
   ```
   https://supabase.com/dashboard/project/lxwkojcsyvwqbzmbxbpp/sql
   ```

2. **执行 SQL 脚本**
   - 打开文件：`database/ticket_reservation_system.sql`
   - 复制全部内容
   - 粘贴到 SQL Editor
   - 点击 **RUN** 执行

3. **验证创建成功**
   - 看到成功提示
   - 在左侧表列表中应该看到新表

---

### 步骤 2：测试数据

执行 SQL 后会自动插入：
- ✅ 10种票价配置
- ✅ 3个参观时段
- ✅ 3条测试订单

可以在 Supabase Table Editor 中查看这些数据。

---

### 步骤 3：前端集成

使用 Supabase 客户端查询和操作数据。

---

## 💻 前端使用示例

### 查询票价列表

```javascript
// 查询所有激活的票价
const { data: prices, error } = await supabaseDB.select(
    'ticket_prices',
    '*',
    { is_active: true }
);

if (data) {
    console.log('票价列表:', prices);
}
```

---

### 查询参观时段

```javascript
// 查询所有可用时段
const { data: timeSlots, error } = await supabaseDB.select(
    'visit_time_slots',
    '*',
    { is_active: true }
);
```

---

### 创建预约订单

```javascript
// 创建新预约
const orderData = {
    visitor_name: '张三',
    visitor_phone: '13800138000',
    visitor_email: 'zhangsan@example.com',
    visit_date: '2025-12-01',
    visit_time: '上午场（9:00-12:00）',
    ticket_type: '旺季成人票',
    ticket_quantity: 2,
    unit_price: 238.00,
    total_price: 476.00,
    discount_amount: 0,
    payment_status: '待支付',
    reservation_status: '待确认'
    // order_number 和 verification_code 会自动生成
};

const result = await supabaseDB.insert('reservations', orderData);

if (result.success) {
    console.log('订单号:', result.data[0].order_number);
    console.log('验证码:', result.data[0].verification_code);
}
```

---

### 查询我的订单

```javascript
// 查询当前用户的所有订单
const { data: myOrders } = await supabaseDB.select(
    'reservations',
    '*',
    { user_id: currentUser.id }
);
```

---

### 更新订单状态

```javascript
// 支付成功后更新状态
const updateData = {
    payment_status: '已支付',
    payment_method: '微信支付',
    payment_time: new Date().toISOString(),
    reservation_status: '已确认',
    transaction_id: 'WX123456789'
};

await supabaseDB.update(
    'reservations',
    updateData,
    { order_number: 'DH202511221234' }
);
```

---

### 取消订单

```javascript
// 取消订单
const cancelData = {
    is_cancelled: true,
    cancel_time: new Date().toISOString(),
    cancel_reason: '行程变更',
    reservation_status: '已取消'
};

await supabaseDB.update(
    'reservations',
    cancelData,
    { order_number: 'DH202511221234' }
);
```

---

### 入园核验

```javascript
// 通过验证码核验入园
const verificationCode = '123456';

const { data: reservation } = await supabaseDB.select(
    'reservations',
    '*',
    { 
        verification_code: verificationCode,
        visit_date: new Date().toISOString().split('T')[0]
    }
);

if (reservation && reservation.length > 0) {
    // 更新为已入园
    await supabaseDB.update(
        'reservations',
        {
            check_in_status: '已入园',
            check_in_time: new Date().toISOString()
        },
        { id: reservation[0].id }
    );
}
```

---

### 提交评价

```javascript
// 参观后提交评价
const reviewData = {
    reservation_id: 'xxx-xxx-xxx',
    user_id: currentUser.id,
    rating: 5,
    service_rating: 5,
    facility_rating: 4,
    guide_rating: 5,
    comment: '非常棒的体验！导游讲解很详细。',
    is_public: true
};

await supabaseDB.insert('reservation_reviews', reviewData);
```

---

## 📊 统计查询

### 今日预约概览

```javascript
// 使用视图查询今日预约
const { data: todayReservations } = await supabaseClient
    .from('v_today_reservations')
    .select('*');
```

---

### 预约统计

```javascript
// 查询某日期的预约统计
const { data: stats } = await supabaseClient
    .from('v_reservation_statistics')
    .select('*')
    .eq('visit_date', '2025-12-01');
```

---

## 🎯 业务场景

### 场景 1：普通游客预约

1. 选择参观日期
2. 选择参观时段
3. 选择票种和数量
4. 填写游客信息
5. 确认订单，获得订单号和验证码
6. 在线支付
7. 参观当天凭验证码入园

---

### 场景 2：团队预约

1. 选择"团队预约"
2. 填写团队信息（团队名称、人数）
3. 选择是否需要导游
4. 填写联系人信息
5. 提交审核
6. 管理员确认后支付

---

### 场景 3：现场核验

1. 游客到达现场
2. 工作人员输入验证码
3. 系统显示预约信息
4. 核对身份后确认入园
5. 更新入园状态

---

### 场景 4：订单管理

1. 用户登录后查看"我的订单"
2. 可查看所有订单状态
3. 可取消未支付的订单
4. 可申请已支付订单的退款
5. 可对已完成的订单进行评价

---

## 🔧 管理功能

### 票价管理
- 添加/编辑/删除票种
- 设置票价和折扣
- 设置有效期

### 时段管理
- 配置参观时段
- 设置每时段最大容量
- 启用/禁用时段

### 订单管理
- 查看所有订单
- 审核团队预约
- 处理退款申请
- 导出订单数据

### 数据统计
- 每日预约统计
- 收入统计
- 游客来源分析
- 评价统计

---

## 📱 功能特性

### ✅ 已实现功能

1. **票价配置系统**
   - 多种票型
   - 季节差异定价
   - 优惠折扣管理

2. **时段管理系统**
   - 灵活的时段配置
   - 容量控制
   - 实时剩余查询

3. **订单管理系统**
   - 完整的订单生命周期
   - 自动订单号生成
   - 验证码核验

4. **支付管理**
   - 多种支付方式
   - 支付状态追踪
   - 退款管理

5. **入园核验**
   - 验证码核验
   - 二维码扫描（预留）
   - 入园记录

6. **评价系统**
   - 多维度评分
   - 评价展示
   - 管理员回复

7. **数据统计**
   - 实时统计
   - 视图查询
   - 数据分析

---

## 🎨 数据字典

### 订单状态枚举

| 字段 | 可选值 |
|------|--------|
| payment_status | 待支付、已支付、支付失败、已退款 |
| reservation_status | 待确认、已确认、已完成、已取消、已过期 |
| check_in_status | 未入园、已入园、已出园 |
| refund_status | 未退款、退款中、已退款、退款失败 |

### 票种类型

- 旺季成人票 - ¥238
- 旺季学生票 - ¥119
- 旺季老人票 - ¥119
- 旺季儿童票 - 免费
- 淡季成人票 - ¥140
- 淡季学生票 - ¥70
- 淡季老人票 - ¥70
- 淡季儿童票 - 免费
- 军人优惠票 - 免费
- 残疾人优惠票 - 免费

---

## 🚨 注意事项

1. **日期限制**
   - 只能预约今天及未来的日期
   - 不能预约过去的日期

2. **容量控制**
   - 每个时段有最大容量限制
   - 达到容量后不可预约

3. **取消政策**
   - 只能取消未支付的订单
   - 已支付订单需申请退款

4. **验证码**
   - 6位数字
   - 参观当天有效
   - 用于现场核验

5. **评价限制**
   - 只能评价已完成的订单
   - 每个订单只能评价一次

---

## 📞 下一步

1. ✅ 执行 SQL 创建数据表
2. ✅ 验证数据表和默认数据
3. ⏳ 创建前端预约页面
4. ⏳ 集成支付接口
5. ⏳ 开发管理后台

---

**创建时间：** 2025-11-22  
**数据库：** Supabase PostgreSQL  
**文件：** `ticket_reservation_system.sql`
