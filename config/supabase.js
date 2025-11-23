// Supabase 配置文件
const SUPABASE_CONFIG = {
    url: 'https://lxwkojcsyvwqbzmbxbpp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx4d2tvamNzeXZ3cWJ6bWJ4YnBwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM2NzgzNTUsImV4cCI6MjA3OTI1NDM1NX0._KaVHf2Y889TwyRoiA8UiZN0XOFq_okWP12b0bSpUkc'
};

// 导出配置
if (typeof module !== 'undefined' && module.exports) {
    module.exports = SUPABASE_CONFIG;
}
