-- ====================================
-- 敦煌文化 - 门票预约系统数据表
-- ====================================
-- 创建日期: 2025-11-22
-- 功能: 完整的门票预约、订单管理、票价配置系统
-- ====================================

-- ====================================
-- 1. 票价配置表 (ticket_prices)
-- ====================================
CREATE TABLE IF NOT EXISTS public.ticket_prices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_type VARCHAR(50) UNIQUE NOT NULL,
    season_type VARCHAR(20) NOT NULL,  -- 旺季/淡季
    visitor_type VARCHAR(50) NOT NULL, -- 成人/学生/老人/儿童/军人/残疾人
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    conditions TEXT,  -- 使用条件说明
    discount_rate DECIMAL(5, 2), -- 折扣率（0-100）
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    valid_from DATE,
    valid_to DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE public.ticket_prices IS '票价配置表';
COMMENT ON COLUMN public.ticket_prices.season_type IS '季节类型：旺季（4-10月）/淡季（11-3月）';
COMMENT ON COLUMN public.ticket_prices.visitor_type IS '游客类型：成人/学生/老人/儿童/军人/残疾人';
COMMENT ON COLUMN public.ticket_prices.conditions IS '使用条件，如：需出示学生证、60岁以上等';

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_ticket_prices_type ON public.ticket_prices(ticket_type);
CREATE INDEX IF NOT EXISTS idx_ticket_prices_active ON public.ticket_prices(is_active);

-- ====================================
-- 2. 参观时段配置表 (visit_time_slots)
-- ====================================
CREATE TABLE IF NOT EXISTS public.visit_time_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    time_slot VARCHAR(50) NOT NULL UNIQUE,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    max_visitors INTEGER DEFAULT 500, -- 每时段最大接待人数
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE public.visit_time_slots IS '参观时段配置表';
COMMENT ON COLUMN public.visit_time_slots.max_visitors IS '每个时段的最大接待人数';

-- 插入默认时段
INSERT INTO public.visit_time_slots (time_slot, start_time, end_time, max_visitors, display_order) VALUES
    ('上午场（9:00-12:00）', '09:00', '12:00', 800, 1),
    ('下午场（14:00-17:00）', '14:00', '17:00', 800, 2),
    ('全天（9:00-17:00）', '09:00', '17:00', 1000, 3)
ON CONFLICT (time_slot) DO NOTHING;

-- ====================================
-- 3. 预约订单表 (reservations) - 增强版
-- ====================================
CREATE TABLE IF NOT EXISTS public.reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    
    -- 订单信息
    order_number VARCHAR(50) UNIQUE NOT NULL,
    order_source VARCHAR(20) DEFAULT 'web', -- web/app/wechat/phone
    
    -- 游客信息
    visitor_name VARCHAR(100) NOT NULL,
    visitor_phone VARCHAR(20) NOT NULL,
    visitor_email VARCHAR(255),
    id_card VARCHAR(18),  -- 身份证号（可选）
    contact_person VARCHAR(100), -- 联系人（团队预约）
    contact_phone VARCHAR(20),   -- 联系人电话
    
    -- 参观信息
    visit_date DATE NOT NULL,
    visit_time_slot_id UUID REFERENCES public.visit_time_slots(id),
    visit_time VARCHAR(50),  -- 冗余字段，方便查询
    ticket_type VARCHAR(50) NOT NULL,
    ticket_price_id UUID REFERENCES public.ticket_prices(id),
    
    -- 票务信息
    adult_count INTEGER DEFAULT 0,    -- 成人票数量
    student_count INTEGER DEFAULT 0,  -- 学生票数量
    child_count INTEGER DEFAULT 0,    -- 儿童票数量
    senior_count INTEGER DEFAULT 0,   -- 老人票数量
    ticket_quantity INTEGER NOT NULL DEFAULT 1, -- 总票数
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    discount_amount DECIMAL(10, 2) DEFAULT 0, -- 优惠金额
    final_price DECIMAL(10, 2) NOT NULL, -- 最终支付金额
    
    -- 团队信息
    is_group BOOLEAN DEFAULT false,
    group_type VARCHAR(20), -- 散客/旅行团/学校团体/企业团体
    group_size INTEGER,
    group_name VARCHAR(200), -- 团队名称
    
    -- 附加服务
    need_guide BOOLEAN DEFAULT false,        -- 是否需要导游
    guide_language VARCHAR(20),              -- 导游语言
    need_wheelchair BOOLEAN DEFAULT false,   -- 是否需要轮椅
    need_audio_guide BOOLEAN DEFAULT false,  -- 是否需要语音导览
    special_requirements TEXT,               -- 特殊需求
    
    -- 支付信息
    payment_status VARCHAR(20) DEFAULT '待支付',
    payment_method VARCHAR(20), -- 微信/支付宝/银行卡/现场支付
    payment_time TIMESTAMP WITH TIME ZONE,
    transaction_id VARCHAR(100), -- 交易流水号
    
    -- 订单状态
    reservation_status VARCHAR(20) DEFAULT '待确认',
    verification_code VARCHAR(10), -- 验证码（用于现场核验）
    qr_code TEXT, -- 二维码数据
    check_in_status VARCHAR(20) DEFAULT '未入园', -- 未入园/已入园/已出园
    check_in_time TIMESTAMP WITH TIME ZONE, -- 实际入园时间
    
    -- 取消/退款信息
    is_cancelled BOOLEAN DEFAULT false,
    cancel_time TIMESTAMP WITH TIME ZONE,
    cancel_reason TEXT,
    refund_status VARCHAR(20), -- 未退款/退款中/已退款/退款失败
    refund_amount DECIMAL(10, 2),
    refund_time TIMESTAMP WITH TIME ZONE,
    
    -- 其他信息
    remarks TEXT,
    admin_notes TEXT, -- 管理员备注
    ip_address VARCHAR(50),
    user_agent TEXT,
    
    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- 约束条件
    CONSTRAINT chk_visit_date_future CHECK (visit_date >= CURRENT_DATE),
    CONSTRAINT chk_ticket_quantity_positive CHECK (ticket_quantity > 0),
    CONSTRAINT chk_prices_positive CHECK (total_price >= 0 AND final_price >= 0)
);

-- 添加注释
COMMENT ON TABLE public.reservations IS '门票预约订单表';
COMMENT ON COLUMN public.reservations.order_number IS '订单号，格式: DH+YYYYMMDD+随机数';
COMMENT ON COLUMN public.reservations.order_source IS '订单来源：web/app/wechat/phone';
COMMENT ON COLUMN public.reservations.payment_status IS '支付状态：待支付/已支付/支付失败/已退款';
COMMENT ON COLUMN public.reservations.reservation_status IS '预约状态：待确认/已确认/已完成/已取消/已过期';
COMMENT ON COLUMN public.reservations.check_in_status IS '入园状态：未入园/已入园/已出园';
COMMENT ON COLUMN public.reservations.verification_code IS '6位数字验证码，用于现场核验';

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_reservations_order_number ON public.reservations(order_number);
CREATE INDEX IF NOT EXISTS idx_reservations_user_id ON public.reservations(user_id);
CREATE INDEX IF NOT EXISTS idx_reservations_visitor_phone ON public.reservations(visitor_phone);
CREATE INDEX IF NOT EXISTS idx_reservations_visit_date ON public.reservations(visit_date);
CREATE INDEX IF NOT EXISTS idx_reservations_status ON public.reservations(reservation_status);
CREATE INDEX IF NOT EXISTS idx_reservations_payment_status ON public.reservations(payment_status);
CREATE INDEX IF NOT EXISTS idx_reservations_created_at ON public.reservations(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reservations_verification_code ON public.reservations(verification_code);

-- ====================================
-- 4. 每日预约统计表 (daily_reservation_stats)
-- ====================================
CREATE TABLE IF NOT EXISTS public.daily_reservation_stats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stat_date DATE UNIQUE NOT NULL,
    time_slot_id UUID REFERENCES public.visit_time_slots(id),
    
    -- 统计数据
    total_reservations INTEGER DEFAULT 0,
    total_visitors INTEGER DEFAULT 0,
    total_revenue DECIMAL(10, 2) DEFAULT 0,
    
    confirmed_count INTEGER DEFAULT 0,
    paid_count INTEGER DEFAULT 0,
    cancelled_count INTEGER DEFAULT 0,
    checked_in_count INTEGER DEFAULT 0,
    
    -- 容量信息
    max_capacity INTEGER DEFAULT 1000,
    remaining_capacity INTEGER DEFAULT 1000,
    occupancy_rate DECIMAL(5, 2) DEFAULT 0, -- 占用率（百分比）
    
    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE public.daily_reservation_stats IS '每日预约统计表';
COMMENT ON COLUMN public.daily_reservation_stats.occupancy_rate IS '占用率 = (总访客数 / 最大容量) * 100';

CREATE INDEX IF NOT EXISTS idx_daily_stats_date ON public.daily_reservation_stats(stat_date DESC);

-- ====================================
-- 5. 预约评价表 (reservation_reviews)
-- ====================================
CREATE TABLE IF NOT EXISTS public.reservation_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reservation_id UUID REFERENCES public.reservations(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    
    -- 评价内容
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    service_rating INTEGER CHECK (service_rating >= 1 AND service_rating <= 5),
    facility_rating INTEGER CHECK (facility_rating >= 1 AND facility_rating <= 5),
    guide_rating INTEGER CHECK (guide_rating >= 1 AND guide_rating <= 5),
    
    comment TEXT,
    photos TEXT[], -- 评价照片URL数组
    
    -- 管理信息
    is_public BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false, -- 是否审核通过
    admin_reply TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE public.reservation_reviews IS '预约评价表';
COMMENT ON COLUMN public.reservation_reviews.rating IS '综合评分（1-5星）';

CREATE INDEX IF NOT EXISTS idx_reviews_reservation_id ON public.reservation_reviews(reservation_id);
CREATE INDEX IF NOT EXISTS idx_reviews_public ON public.reservation_reviews(is_public);

-- ====================================
-- 6. 创建触发器：自动更新 updated_at
-- ====================================
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 应用到各表
CREATE TRIGGER update_ticket_prices_timestamp
    BEFORE UPDATE ON public.ticket_prices
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_reservations_timestamp
    BEFORE UPDATE ON public.reservations
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_daily_stats_timestamp
    BEFORE UPDATE ON public.daily_reservation_stats
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_reviews_timestamp
    BEFORE UPDATE ON public.reservation_reviews
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

-- ====================================
-- 7. 创建函数：生成订单号
-- ====================================
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TEXT AS $$
DECLARE
    order_num TEXT;
    counter INTEGER := 0;
BEGIN
    LOOP
        order_num := 'DH' || TO_CHAR(NOW(), 'YYYYMMDD') || LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
        
        -- 检查是否已存在
        IF NOT EXISTS (SELECT 1 FROM public.reservations WHERE order_number = order_num) THEN
            RETURN order_num;
        END IF;
        
        counter := counter + 1;
        IF counter > 100 THEN
            RAISE EXCEPTION '无法生成唯一订单号';
        END IF;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_order_number() IS '生成唯一订单号: DH + YYYYMMDD + 4位随机数';

-- ====================================
-- 8. 创建函数：生成验证码
-- ====================================
CREATE OR REPLACE FUNCTION generate_verification_code()
RETURNS VARCHAR(6) AS $$
BEGIN
    RETURN LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_verification_code() IS '生成6位数字验证码';

-- ====================================
-- 9. 创建触发器：自动生成订单号和验证码
-- ====================================
CREATE OR REPLACE FUNCTION auto_generate_order_info()
RETURNS TRIGGER AS $$
BEGIN
    -- 如果没有订单号，自动生成
    IF NEW.order_number IS NULL OR NEW.order_number = '' THEN
        NEW.order_number := generate_order_number();
    END IF;
    
    -- 如果没有验证码，自动生成
    IF NEW.verification_code IS NULL OR NEW.verification_code = '' THEN
        NEW.verification_code := generate_verification_code();
    END IF;
    
    -- 计算最终价格
    IF NEW.discount_amount IS NULL THEN
        NEW.discount_amount := 0;
    END IF;
    NEW.final_price := NEW.total_price - NEW.discount_amount;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_insert_reservation
    BEFORE INSERT ON public.reservations
    FOR EACH ROW
    EXECUTE FUNCTION auto_generate_order_info();

-- ====================================
-- 10. Row Level Security (RLS) 策略
-- ====================================

-- 启用 RLS
ALTER TABLE public.ticket_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visit_time_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_reservation_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservation_reviews ENABLE ROW LEVEL SECURITY;

-- 票价表：所有人可查看激活的票价
CREATE POLICY "anyone_can_view_active_prices"
    ON public.ticket_prices FOR SELECT
    TO public
    USING (is_active = true);

-- 时段表：所有人可查看激活的时段
CREATE POLICY "anyone_can_view_active_time_slots"
    ON public.visit_time_slots FOR SELECT
    TO public
    USING (is_active = true);

-- 预约表：所有人可以创建预约
CREATE POLICY "anyone_can_create_reservations"
    ON public.reservations FOR INSERT
    TO public
    WITH CHECK (true);

-- 预约表：用户可查看自己的预约
CREATE POLICY "users_can_view_own_reservations"
    ON public.reservations FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

-- 预约表：未登录用户可通过手机号查看
CREATE POLICY "anonymous_can_view_by_phone"
    ON public.reservations FOR SELECT
    TO public
    USING (true); -- 前端需要验证手机号和验证码

-- 预约表：用户可更新自己的预约（限定条件）
CREATE POLICY "users_can_update_own_reservations"
    ON public.reservations FOR UPDATE
    TO authenticated
    USING (
        auth.uid() = user_id 
        AND reservation_status IN ('待确认', '已确认')
        AND payment_status != '已支付'
    );

-- 统计表：所有人可查看
CREATE POLICY "anyone_can_view_stats"
    ON public.daily_reservation_stats FOR SELECT
    TO public
    USING (true);

-- 评价表：所有人可查看公开评价
CREATE POLICY "anyone_can_view_public_reviews"
    ON public.reservation_reviews FOR SELECT
    TO public
    USING (is_public = true AND is_verified = true);

-- 评价表：用户可创建评价
CREATE POLICY "users_can_create_reviews"
    ON public.reservation_reviews FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- ====================================
-- 11. 插入票价数据
-- ====================================
INSERT INTO public.ticket_prices (ticket_type, season_type, visitor_type, price, description, conditions, discount_rate, display_order) VALUES
    -- 旺季票价（4-10月）
    ('旺季成人票', '旺季', '成人', 238.00, '莫高窟旺季全价票', '18-60岁成人', 0, 1),
    ('旺季学生票', '旺季', '学生', 119.00, '莫高窟旺季学生票', '需出示有效学生证', 50, 2),
    ('旺季老人票', '旺季', '老人', 119.00, '莫高窟旺季老人票', '60岁以上老人，需出示身份证', 50, 3),
    ('旺季儿童票', '旺季', '儿童', 0.00, '莫高窟旺季儿童免费票', '6岁以下或身高1.2米以下', 100, 4),
    
    -- 淡季票价（11-3月）
    ('淡季成人票', '淡季', '成人', 140.00, '莫高窟淡季全价票', '18-60岁成人', 0, 5),
    ('淡季学生票', '淡季', '学生', 70.00, '莫高窟淡季学生票', '需出示有效学生证', 50, 6),
    ('淡季老人票', '淡季', '老人', 70.00, '莫高窟淡季老人票', '60岁以上老人，需出示身份证', 50, 7),
    ('淡季儿童票', '淡季', '儿童', 0.00, '莫高窟淡季儿童免费票', '6岁以下或身高1.2米以下', 100, 8),
    
    -- 特殊优惠票
    ('军人优惠票', '全年', '军人', 0.00, '现役军人免费', '需出示军官证', 100, 9),
    ('残疾人优惠票', '全年', '残疾人', 0.00, '残疾人免费', '需出示残疾证', 100, 10)
ON CONFLICT (ticket_type) DO UPDATE SET
    price = EXCLUDED.price,
    description = EXCLUDED.description,
    updated_at = NOW();

-- ====================================
-- 12. 创建视图：预约统计
-- ====================================
CREATE OR REPLACE VIEW v_reservation_statistics AS
SELECT 
    visit_date,
    visit_time,
    COUNT(*) as total_orders,
    SUM(ticket_quantity) as total_tickets,
    SUM(final_price) as total_revenue,
    COUNT(CASE WHEN reservation_status = '已确认' THEN 1 END) as confirmed_orders,
    COUNT(CASE WHEN payment_status = '已支付' THEN 1 END) as paid_orders,
    COUNT(CASE WHEN is_cancelled = true THEN 1 END) as cancelled_orders,
    COUNT(CASE WHEN check_in_status = '已入园' THEN 1 END) as checked_in_orders
FROM public.reservations
WHERE is_cancelled = false
GROUP BY visit_date, visit_time
ORDER BY visit_date DESC, visit_time;

COMMENT ON VIEW v_reservation_statistics IS '预约统计视图';

-- ====================================
-- 13. 创建视图：今日预约概览
-- ====================================
CREATE OR REPLACE VIEW v_today_reservations AS
SELECT 
    r.id,
    r.order_number,
    r.visitor_name,
    r.visitor_phone,
    r.visit_time,
    r.ticket_quantity,
    r.final_price,
    r.payment_status,
    r.reservation_status,
    r.check_in_status,
    r.verification_code,
    r.created_at
FROM public.reservations r
WHERE r.visit_date = CURRENT_DATE
  AND r.is_cancelled = false
ORDER BY r.created_at DESC;

COMMENT ON VIEW v_today_reservations IS '今日预约概览';

-- ====================================
-- 14. 插入测试数据（可选）
-- ====================================
-- 插入测试预约订单
INSERT INTO public.reservations (
    visitor_name, visitor_phone, visitor_email,
    visit_date, visit_time, ticket_type,
    ticket_quantity, unit_price, total_price, final_price,
    payment_status, reservation_status
) VALUES
    ('张三', '13800138001', 'zhangsan@example.com', 
     CURRENT_DATE + INTERVAL '3 days', '上午场（9:00-12:00）', '旺季成人票',
     2, 238.00, 476.00, 476.00, '已支付', '已确认'),
    
    ('李四', '13900139002', 'lisi@example.com',
     CURRENT_DATE + INTERVAL '5 days', '下午场（14:00-17:00）', '淡季学生票',
     1, 70.00, 70.00, 70.00, '待支付', '待确认'),
    
    ('王五', '13700137003', 'wangwu@example.com',
     CURRENT_DATE + INTERVAL '1 week', '全天（9:00-17:00）', '旺季成人票',
     4, 238.00, 952.00, 900.00, '已支付', '已确认')
ON CONFLICT DO NOTHING;

-- ====================================
-- 完成提示
-- ====================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ 门票预约系统数据表创建完成！';
    RAISE NOTICE '========================================';
    RAISE NOTICE '已创建的表:';
    RAISE NOTICE '  ✓ ticket_prices (票价配置表)';
    RAISE NOTICE '  ✓ visit_time_slots (参观时段配置表)';
    RAISE NOTICE '  ✓ reservations (预约订单表)';
    RAISE NOTICE '  ✓ daily_reservation_stats (每日统计表)';
    RAISE NOTICE '  ✓ reservation_reviews (预约评价表)';
    RAISE NOTICE '';
    RAISE NOTICE '已创建的视图:';
    RAISE NOTICE '  ✓ v_reservation_statistics (预约统计)';
    RAISE NOTICE '  ✓ v_today_reservations (今日预约)';
    RAISE NOTICE '';
    RAISE NOTICE '已创建的功能:';
    RAISE NOTICE '  ✓ 自动生成订单号';
    RAISE NOTICE '  ✓ 自动生成验证码';
    RAISE NOTICE '  ✓ 自动计算价格';
    RAISE NOTICE '  ✓ RLS 安全策略';
    RAISE NOTICE '';
    RAISE NOTICE '默认数据:';
    RAISE NOTICE '  ✓ 10种票价配置';
    RAISE NOTICE '  ✓ 3个参观时段';
    RAISE NOTICE '  ✓ 3条测试订单';
    RAISE NOTICE '========================================';
END $$;
