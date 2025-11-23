// Supabase 客户端初始化
// 引入 Supabase 配置
const { url: SUPABASE_URL, anonKey: SUPABASE_ANON_KEY } = SUPABASE_CONFIG;

// 创建 Supabase 客户端
const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// 导出客户端供其他模块使用
if (typeof window !== 'undefined') {
    window.supabaseClient = supabaseClient;
}

// 用户认证相关函数
const auth = {
    // 用户注册
    async signUp(email, password, userData = {}) {
        try {
            const { data, error } = await supabaseClient.auth.signUp({
                email: email,
                password: password,
                options: {
                    data: userData
                }
            });
            
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('注册失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 用户登录
    async signIn(email, password) {
        try {
            const { data, error } = await supabaseClient.auth.signInWithPassword({
                email: email,
                password: password
            });
            
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('登录失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 用户登出
    async signOut() {
        try {
            const { error } = await supabaseClient.auth.signOut();
            if (error) throw error;
            return { success: true };
        } catch (error) {
            console.error('登出失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 获取当前用户
    async getCurrentUser() {
        try {
            const { data: { user }, error } = await supabaseClient.auth.getUser();
            if (error) throw error;
            return { success: true, user };
        } catch (error) {
            console.error('获取用户信息失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 获取当前会话
    async getSession() {
        try {
            const { data, error } = await supabaseClient.auth.getSession();
            if (error) throw error;
            return { success: true, session: data.session };
        } catch (error) {
            console.error('获取会话失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 监听认证状态变化
    onAuthStateChange(callback) {
        const { data } = supabaseClient.auth.onAuthStateChange((event, session) => {
            callback(event, session);
        });
        return data.subscription;
    },

    // 重置密码
    async resetPassword(email) {
        try {
            const { data, error } = await supabaseClient.auth.resetPasswordForEmail(email, {
                redirectTo: `${window.location.origin}/reset-password.html`
            });
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('密码重置失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 更新用户信息
    async updateUser(updates) {
        try {
            const { data, error } = await supabaseClient.auth.updateUser(updates);
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('更新用户信息失败:', error.message);
            return { success: false, error: error.message };
        }
    }
};

// 数据库操作相关函数
const database = {
    // 查询数据
    async select(table, columns = '*', filters = {}) {
        try {
            let query = supabaseClient.from(table).select(columns);
            
            // 应用过滤条件
            Object.entries(filters).forEach(([key, value]) => {
                query = query.eq(key, value);
            });
            
            const { data, error } = await query;
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('查询数据失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 插入数据
    async insert(table, data) {
        try {
            const { data: result, error } = await supabaseClient
                .from(table)
                .insert(data)
                .select();
            
            if (error) throw error;
            return { success: true, data: result };
        } catch (error) {
            console.error('插入数据失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 更新数据
    async update(table, updates, filters = {}) {
        try {
            let query = supabaseClient.from(table).update(updates);
            
            // 应用过滤条件
            Object.entries(filters).forEach(([key, value]) => {
                query = query.eq(key, value);
            });
            
            const { data, error } = await query.select();
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('更新数据失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // 删除数据
    async delete(table, filters = {}) {
        try {
            let query = supabaseClient.from(table).delete();
            
            // 应用过滤条件
            Object.entries(filters).forEach(([key, value]) => {
                query = query.eq(key, value);
            });
            
            const { data, error } = await query;
            if (error) throw error;
            return { success: true, data };
        } catch (error) {
            console.error('删除数据失败:', error.message);
            return { success: false, error: error.message };
        }
    },

    // Upsert 数据（插入或更新）
    async upsert(table, data) {
        try {
            const { data: result, error } = await supabaseClient
                .from(table)
                .upsert(data)
                .select();
            
            if (error) throw error;
            return { success: true, data: result };
        } catch (error) {
            console.error('Upsert 操作失败:', error.message);
            return { success: false, error: error.message };
        }
    }
};

// 导出 API
if (typeof window !== 'undefined') {
    window.supabaseAuth = auth;
    window.supabaseDB = database;
}
