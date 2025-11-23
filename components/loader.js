// 动态加载导航栏组件
document.addEventListener('DOMContentLoaded', function() {
    const navbarPlaceholder = document.getElementById('navbar-placeholder');
    if (navbarPlaceholder) {
        // 创建导航栏HTML
        const navbarHTML = `
            <nav class="navbar">
                <div class="container">
                    <div class="navbar-brand">
                        <a href="index.html">敦煌文化</a>
                    </div>
                    <div class="navbar-menu">
                        <a href="index.html">首页</a>
                        <a href="history.html">敦煌历史</a>
                        <a href="murals.html">壁画艺术</a>
                        <a href="guide.html">参观指南</a>
                        <a href="messages.html">在线留言</a>
                        <a href="contact.html">联系我们</a>
                        <a href="login.html" id="loginButton">登录</a>
                        <div class="user-menu" id="userMenu" style="display: none;">
                            <span id="userName"></span>
                            <div class="dropdown-menu">
                                <a href="profile.html">个人中心</a>
                                <a href="messages.html">我的留言</a>
                                <a href="#" id="logoutButton">退出登录</a>
                            </div>
                        </div>
                    </div>
                </div>
            </nav>
        `;
        navbarPlaceholder.innerHTML = navbarHTML;
        
        // 添加导航栏交互逻辑
        initNavbar();
    }
});

function initNavbar() {
    // 检查用户登录状态的简单实现
    // 在实际应用中，您需要根据实际情况调整此逻辑
    const userLoggedIn = localStorage.getItem('userLoggedIn') === 'true';
    
    const loginButton = document.getElementById('loginButton');
    const userMenu = document.getElementById('userMenu');
    const userName = document.getElementById('userName');
    const logoutButton = document.getElementById('logoutButton');
    
    if (userLoggedIn && loginButton && userMenu && userName) {
        // 用户已登录
        const user = JSON.parse(localStorage.getItem('user') || '{}');
        userName.textContent = user.name || '用户';
        
        loginButton.style.display = 'none';
        userMenu.style.display = 'block';
        
        // 退出登录功能
        if (logoutButton) {
            logoutButton.addEventListener('click', function(e) {
                e.preventDefault();
                localStorage.removeItem('userLoggedIn');
                localStorage.removeItem('user');
                window.location.reload();
            });
        }
    }
}

// 添加CSS样式
const navbarCSS = `
.navbar {
    background-color: #5c3d2e;
    padding: 1rem 0;
    box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
    position: sticky;
    top: 0;
    z-index: 1000;
}

.navbar .container {
    display: flex;
    justify-content: space-between;
    align-items: center;
    max-width: 1200px;
    margin: 0 auto;
    padding: 0 1rem;
}

.navbar-brand a {
    color: #f0e6d2;
    font-size: 1.5rem;
    font-weight: bold;
    text-decoration: none;
}

.navbar-menu {
    display: flex;
    align-items: center;
    gap: 1rem;
}

.navbar-menu a {
    color: #f0e6d2;
    text-decoration: none;
    padding: 0.5rem 1rem;
    border-radius: 4px;
    transition: background-color 0.3s;
}

.navbar-menu a:hover {
    background-color: rgba(240, 230, 210, 0.2);
}

.user-menu {
    position: relative;
    display: inline-block;
}

.dropdown-menu {
    display: none;
    position: absolute;
    right: 0;
    top: 100%;
    background-color: #5c3d2e;
    min-width: 160px;
    box-shadow: 0 8px 16px rgba(0, 0, 0, 0.2);
    z-index: 1;
    border-radius: 4px;
    overflow: hidden;
}

.dropdown-menu a {
    display: block;
    padding: 12px 16px;
    text-decoration: none;
    color: #f0e6d2;
}

.dropdown-menu a:hover {
    background-color: rgba(240, 230, 210, 0.2);
}
`;

// 将CSS添加到页面
const styleElement = document.createElement('style');
styleElement.textContent = navbarCSS;
document.head.appendChild(styleElement);