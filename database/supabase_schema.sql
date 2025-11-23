-- ========================================
-- 敦煌文化项目 - Supabase 数据库架构
-- ========================================
-- 创建日期: 2024-11-21
-- 数据库: PostgreSQL 17 (Supabase)
-- 项目: dunhuang (lxwkojcsyvwqbzmbxbpp)
-- ========================================

-- 1. 用户表 (users)
-- 注意: Supabase Auth 会自动管理 auth.users 表
-- 这里创建一个 public.users 表来存储额外的用户信息
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username VARCHAR(50) UNIQUE,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    user_type VARCHAR(50) DEFAULT '普通游客',
    avatar_url TEXT,
    status VARCHAR(20) DEFAULT '正常',
    last_login_time TIMESTAMP,
    last_login_ip VARCHAR(50),
    total_visits INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 为用户表添加注释
COMMENT ON TABLE public.users IS '用户扩展信息表';
COMMENT ON COLUMN public.users.id IS '用户ID，关联 auth.users';
COMMENT ON COLUMN public.users.username IS '用户名';
COMMENT ON COLUMN public.users.full_name IS '真实姓名';
COMMENT ON COLUMN public.users.phone IS '手机号';
COMMENT ON COLUMN public.users.user_type IS '用户类型: 普通游客/学生/老人/军人/残疾人/管理员';
COMMENT ON COLUMN public.users.total_visits IS '累计参观次数';

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_users_username ON public.users(username);
CREATE INDEX IF NOT EXISTS idx_users_phone ON public.users(phone);
CREATE INDEX IF NOT EXISTS idx_users_user_type ON public.users(user_type);

-- ========================================

-- 2. 预约表 (reservations)
CREATE TABLE IF NOT EXISTS public.reservations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    visitor_name VARCHAR(50) NOT NULL,
    visitor_phone VARCHAR(20) NOT NULL,
    visitor_email VARCHAR(100),
    id_card VARCHAR(18),
    visit_date DATE NOT NULL,
    visit_time VARCHAR(20),
    ticket_type VARCHAR(50),
    ticket_quantity INT DEFAULT 1,
    unit_price DECIMAL(10, 2),
    total_price DECIMAL(10, 2),
    group_type VARCHAR(20),
    group_size INT,
    need_guide BOOLEAN DEFAULT FALSE,
    need_wheelchair BOOLEAN DEFAULT FALSE,
    special_requirements TEXT,
    payment_status VARCHAR(20) DEFAULT '未支付',
    payment_method VARCHAR(20),
    payment_time TIMESTAMP,
    reservation_status VARCHAR(20) DEFAULT '待确认',
    cancel_reason VARCHAR(255),
    qr_code TEXT,
    remarks TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 为预约表添加注释
COMMENT ON TABLE public.reservations IS '预约订单表';
COMMENT ON COLUMN public.reservations.order_number IS '订单号，格式: DH+时间戳';
COMMENT ON COLUMN public.reservations.visit_time IS '参观时段: 上午/下午';
COMMENT ON COLUMN public.reservations.ticket_type IS '票种: 旺季全价/旺季优惠/淡季全价/淡季优惠/免费';
COMMENT ON COLUMN public.reservations.group_type IS '游客类型: 散客/团队';
COMMENT ON COLUMN public.reservations.payment_status IS '支付状态: 未支付/已支付/已退款';
COMMENT ON COLUMN public.reservations.reservation_status IS '预约状态: 待确认/已确认/已完成/已取消/已过期';

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_reservations_order_number ON public.reservations(order_number);
CREATE INDEX IF NOT EXISTS idx_reservations_user_id ON public.reservations(user_id);
CREATE INDEX IF NOT EXISTS idx_reservations_visit_date ON public.reservations(visit_date);
CREATE INDEX IF NOT EXISTS idx_reservations_status ON public.reservations(reservation_status);
CREATE INDEX IF NOT EXISTS idx_reservations_created_at ON public.reservations(created_at DESC);

-- ========================================

-- 3. 留言表 (messages)
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    visitor_name VARCHAR(50) NOT NULL,
    visitor_email VARCHAR(100) NOT NULL,
    visitor_phone VARCHAR(20),
    subject VARCHAR(200) NOT NULL,
    message_type VARCHAR(50) DEFAULT '其他',
    content TEXT NOT NULL,
    attachment_url TEXT,
    ip_address VARCHAR(50),
    status VARCHAR(20) DEFAULT '待处理',
    priority VARCHAR(20) DEFAULT '中',
    reply_content TEXT,
    replied_by VARCHAR(50),
    replied_at TIMESTAMP,
    is_public BOOLEAN DEFAULT FALSE,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 为留言表添加注释
COMMENT ON TABLE public.messages IS '用户留言反馈表';
COMMENT ON COLUMN public.messages.message_type IS '留言类型: 参观咨询/预约问题/建议反馈/投诉举报/表扬感谢/其他';
COMMENT ON COLUMN public.messages.status IS '处理状态: 待处理/处理中/已回复/已关闭';
COMMENT ON COLUMN public.messages.priority IS '优先级: 低/中/高/紧急';
COMMENT ON COLUMN public.messages.is_public IS '是否公开显示（用于FAQ）';
COMMENT ON COLUMN public.messages.rating IS '满意度评分: 1-5分';

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_messages_user_id ON public.messages(user_id);
CREATE INDEX IF NOT EXISTS idx_messages_status ON public.messages(status);
CREATE INDEX IF NOT EXISTS idx_messages_message_type ON public.messages(message_type);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON public.messages(created_at DESC);

-- ========================================

-- 4. 创建自动更新 updated_at 的触发器函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 为每个表添加更新触发器
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_reservations_updated_at
    BEFORE UPDATE ON public.reservations
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_messages_updated_at
    BEFORE UPDATE ON public.messages
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ========================================

-- 5. Row Level Security (RLS) 策略
-- 启用 RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- 用户表 RLS 策略
-- 用户可以查看所有用户信息（公开信息）
CREATE POLICY "Users can view all users"
    ON public.users FOR SELECT
    USING (true);

-- 用户只能更新自己的信息
CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id);

-- 用户可以插入自己的信息
CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id);

-- 预约表 RLS 策略
-- 用户可以查看自己的预约
CREATE POLICY "Users can view own reservations"
    ON public.reservations FOR SELECT
    USING (auth.uid() = user_id OR user_id IS NULL);

-- 用户可以创建预约
CREATE POLICY "Users can create reservations"
    ON public.reservations FOR INSERT
    WITH CHECK (true);

-- 用户可以更新自己的预约
CREATE POLICY "Users can update own reservations"
    ON public.reservations FOR UPDATE
    USING (auth.uid() = user_id);

-- 留言表 RLS 策略
-- 用户可以查看自己的留言
CREATE POLICY "Users can view own messages"
    ON public.messages FOR SELECT
    USING (auth.uid() = user_id OR user_id IS NULL);

-- 所有人可以查看公开的留言
CREATE POLICY "Everyone can view public messages"
    ON public.messages FOR SELECT
    USING (is_public = true);

-- 用户可以创建留言
CREATE POLICY "Users can create messages"
    ON public.messages FOR INSERT
    WITH CHECK (true);

-- 用户可以更新自己的留言
CREATE POLICY "Users can update own messages"
    ON public.messages FOR UPDATE
    USING (auth.uid() = user_id);

-- ========================================

-- 6. 创建视图 - 预约统计
CREATE OR REPLACE VIEW reservation_stats AS
SELECT 
    visit_date,
    COUNT(*) as total_orders,
    SUM(ticket_quantity) as total_tickets,
    SUM(total_price) as total_revenue,
    COUNT(CASE WHEN reservation_status = '已确认' THEN 1 END) as confirmed_orders,
    COUNT(CASE WHEN payment_status = '已支付' THEN 1 END) as paid_orders
FROM public.reservations
GROUP BY visit_date
ORDER BY visit_date DESC;

COMMENT ON VIEW reservation_stats IS '预约统计视图';

-- ========================================

-- 7. 创建视图 - 用户预约历史
CREATE OR REPLACE VIEW user_reservation_history AS
SELECT 
    r.id,
    r.user_id,
    u.username,
    u.full_name,
    r.order_number,
    r.visit_date,
    r.visit_time,
    r.ticket_quantity,
    r.total_price,
    r.reservation_status,
    r.payment_status,
    r.created_at
FROM public.reservations r
LEFT JOIN public.users u ON r.user_id = u.id
ORDER BY r.created_at DESC;

COMMENT ON VIEW user_reservation_history IS '用户预约历史视图';

-- ========================================

-- 8. 插入测试数据（可选）
-- 注意: 实际用户会通过 Supabase Auth 创建

-- 插入票价参考数据（可以创建一个价格配置表）
CREATE TABLE IF NOT EXISTS public.ticket_prices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ticket_type VARCHAR(50) UNIQUE NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

COMMENT ON TABLE public.ticket_prices IS '票价配置表';

INSERT INTO public.ticket_prices (ticket_type, price, description) VALUES
    ('旺季全价', 180.00, '旺季成人全价票（4月-10月）'),
    ('旺季优惠', 90.00, '旺季学生/老人/军人优惠票'),
    ('淡季全价', 120.00, '淡季成人全价票（11月-3月）'),
    ('淡季优惠', 60.00, '淡季学生/老人/军人优惠票'),
    ('免费', 0.00, '特殊人群免费票')
ON CONFLICT (ticket_type) DO NOTHING;

-- ========================================

-- 9. 创建存储过程 - 生成订单号
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TEXT AS $$
DECLARE
    order_num TEXT;
BEGIN
    order_num := 'DH' || TO_CHAR(NOW(), 'YYYYMMDD') || LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
    RETURN order_num;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_order_number() IS '生成订单号: DH + 日期 + 4位随机数';

-- ========================================

-- 10. 创建存储过程 - 自动创建用户扩展信息
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, created_at, updated_at)
    VALUES (NEW.id, NOW(), NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 当 auth.users 创建新用户时，自动在 public.users 中创建对应记录
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ========================================

-- 执行完成提示
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '敦煌文化项目数据库架构创建完成！';
    RAISE NOTICE '========================================';
    RAISE NOTICE '已创建的表:';
    RAISE NOTICE '  ✓ public.users (用户扩展信息表)';
    RAISE NOTICE '  ✓ public.reservations (预约订单表)';
    RAISE NOTICE '  ✓ public.messages (留言反馈表)';
    RAISE NOTICE '  ✓ public.ticket_prices (票价配置表)';
    RAISE NOTICE '';
    RAISE NOTICE '已创建的视图:';
    RAISE NOTICE '  ✓ reservation_stats (预约统计)';
    RAISE NOTICE '  ✓ user_reservation_history (用户预约历史)';
    RAISE NOTICE '';
    RAISE NOTICE '已启用的功能:';
    RAISE NOTICE '  ✓ Row Level Security (RLS)';
    RAISE NOTICE '  ✓ 自动更新时间戳';
    RAISE NOTICE '  ✓ 新用户自动创建扩展信息';
    RAISE NOTICE '========================================';
END $$;
