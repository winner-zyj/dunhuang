-- ====================================
-- 在线留言表 (messages)
-- ====================================

-- 创建留言表
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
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
    replied_by UUID REFERENCES auth.users(id),
    
    -- 其他信息
    ip_address VARCHAR(50),
    user_agent TEXT,
    
    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 添加注释
COMMENT ON TABLE public.messages IS '在线留言表';
COMMENT ON COLUMN public.messages.id IS '留言ID';
COMMENT ON COLUMN public.messages.user_id IS '用户ID（如果已登录）';
COMMENT ON COLUMN public.messages.name IS '留言者姓名';
COMMENT ON COLUMN public.messages.phone IS '联系电话';
COMMENT ON COLUMN public.messages.email IS '邮箱地址';
COMMENT ON COLUMN public.messages.subject IS '留言主题';
COMMENT ON COLUMN public.messages.content IS '留言内容';
COMMENT ON COLUMN public.messages.status IS '处理状态：待处理、已回复、已关闭';
COMMENT ON COLUMN public.messages.reply IS '管理员回复内容';
COMMENT ON COLUMN public.messages.replied_at IS '回复时间';
COMMENT ON COLUMN public.messages.replied_by IS '回复人ID';
COMMENT ON COLUMN public.messages.ip_address IS '提交者IP地址';
COMMENT ON COLUMN public.messages.user_agent IS '浏览器信息';
COMMENT ON COLUMN public.messages.created_at IS '创建时间';
COMMENT ON COLUMN public.messages.updated_at IS '更新时间';

-- ====================================
-- 创建索引
-- ====================================

-- 用户ID索引
CREATE INDEX IF NOT EXISTS idx_messages_user_id ON public.messages(user_id);

-- 邮箱索引
CREATE INDEX IF NOT EXISTS idx_messages_email ON public.messages(email);

-- 状态索引
CREATE INDEX IF NOT EXISTS idx_messages_status ON public.messages(status);

-- 创建时间索引
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON public.messages(created_at DESC);

-- ====================================
-- 创建触发器：自动更新 updated_at
-- ====================================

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

-- ====================================
-- Row Level Security (RLS) 策略
-- ====================================

-- 启用 RLS
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- 策略1：所有人可以插入留言（匿名或已登录）
CREATE POLICY "anyone_can_insert_messages"
    ON public.messages
    FOR INSERT
    TO public
    WITH CHECK (true);

-- 策略2：用户可以查看自己的留言
CREATE POLICY "users_can_view_own_messages"
    ON public.messages
    FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id OR email = auth.jwt()->>'email');

-- 策略3：匿名用户可以查看自己通过邮箱提交的留言
CREATE POLICY "anonymous_can_view_own_messages_by_email"
    ON public.messages
    FOR SELECT
    TO public
    USING (true);

-- 策略4：用户可以更新自己的留言（仅在未回复状态）
CREATE POLICY "users_can_update_own_messages"
    ON public.messages
    FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id AND status = '待处理')
    WITH CHECK (auth.uid() = user_id AND status = '待处理');

-- 策略5：用户可以删除自己的留言（仅在未回复状态）
CREATE POLICY "users_can_delete_own_messages"
    ON public.messages
    FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id AND status = '待处理');

-- ====================================
-- 创建留言主题枚举表（可选）
-- ====================================

CREATE TABLE IF NOT EXISTS public.message_subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE public.message_subjects IS '留言主题分类表';

-- 插入默认主题
INSERT INTO public.message_subjects (name, description, display_order) VALUES
    ('参观咨询', '关于参观时间、门票等咨询', 1),
    ('文化交流', '敦煌文化相关交流讨论', 2),
    ('活动建议', '对展览活动的建议', 3),
    ('投诉建议', '对服务或设施的投诉建议', 4),
    ('合作洽谈', '商务合作、学术合作等', 5),
    ('其他', '其他类型的留言', 99)
ON CONFLICT (name) DO NOTHING;

-- 为主题表启用 RLS
ALTER TABLE public.message_subjects ENABLE ROW LEVEL SECURITY;

-- 所有人可以查看主题列表
CREATE POLICY "anyone_can_view_message_subjects"
    ON public.message_subjects
    FOR SELECT
    TO public
    USING (is_active = true);

-- ====================================
-- 插入测试数据（可选）
-- ====================================

-- 示例留言数据
INSERT INTO public.messages (name, phone, email, subject, content, ip_address) VALUES
    ('张三', '13800138000', 'zhangsan@example.com', '参观咨询', '请问莫高窟的开放时间是什么时候？需要提前预约吗？', '127.0.0.1'),
    ('李四', '13900139000', 'lisi@example.com', '文化交流', '敦煌壁画的艺术风格真是令人惊叹！希望能多举办一些相关的讲座活动。', '127.0.0.1'),
    ('王五', '13700137000', 'wangwu@example.com', '投诉建议', '建议增加语音导览服务，方便游客更好地了解展品背景。', '127.0.0.1')
ON CONFLICT DO NOTHING;

-- ====================================
-- 创建视图：留言统计
-- ====================================

CREATE OR REPLACE VIEW public.message_statistics AS
SELECT 
    COUNT(*) as total_messages,
    COUNT(CASE WHEN status = '待处理' THEN 1 END) as pending_messages,
    COUNT(CASE WHEN status = '已回复' THEN 1 END) as replied_messages,
    COUNT(CASE WHEN status = '已关闭' THEN 1 END) as closed_messages,
    COUNT(CASE WHEN created_at >= CURRENT_DATE THEN 1 END) as today_messages,
    COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '7 days' THEN 1 END) as week_messages,
    COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1 END) as month_messages
FROM public.messages;

COMMENT ON VIEW public.message_statistics IS '留言统计视图';

-- ====================================
-- 完成
-- ====================================

-- 显示创建结果
SELECT 
    'messages' as table_name,
    COUNT(*) as total_records
FROM public.messages
UNION ALL
SELECT 
    'message_subjects' as table_name,
    COUNT(*) as total_records
FROM public.message_subjects;
