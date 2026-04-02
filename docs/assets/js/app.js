// 导航数据
const NAV = [
    {
        group: '开始', items: [
            { id: 'overview', label: '项目介绍' },
            { id: 'quickstart', label: '快速开始' },
            { id: 'structure', label: '目录结构' }
        ]
    },
    {
        group: '核心架构', items: [
            { id: 'network', label: '网络层' },
            { id: 'state', label: '状态管理' },
            { id: 'router', label: '路由系统' },
            { id: 'storage', label: '本地存储' },
            { id: 'theme', label: '主题系统' },
            { id: 'i18n', label: '国际化' }
        ]
    },
    {
        group: '核心服务', items: [
            { id: 'logger', label: '日志服务' },
            { id: 'permission', label: '权限管理' },
            { id: 'config', label: '配置管理' }
        ]
    },
    {
        group: '组件库', items: [
            { id: 'comp-overview', label: '组件概览' },
            { id: 'design-tokens', label: '设计令牌' },
            { id: 'comp-button', label: 'YButton 按钮' },
            { id: 'comp-input', label: 'YInput 输入框' },
            { id: 'comp-dialog', label: 'YDialog 对话框' },
            { id: 'comp-toast', label: 'YToast 提示' },
            { id: 'comp-loading', label: 'YLoading 加载' },
            { id: 'comp-list', label: 'YListView 列表' },
            { id: 'comp-card', label: 'YCard 卡片' },
            { id: 'comp-more', label: '更多组件' }
        ]
    },
    {
        group: '开发指南', items: [
            { id: 'dev-guide', label: '开发规范' },
            { id: 'best-practice', label: '最佳实践' }
        ]
    },
    {
        group: '插件配置', items: [
            { id: 'plugins', label: '插件列表' },
            { id: 'build-runner', label: '代码生成' }
        ]
    }
];

// 渲染导航
function renderNav() {
    const nav = document.getElementById('nav');
    let html = '';
    NAV.forEach(group => {
        html += `<div class="nav-group"><div class="nav-title">${group.group}</div>`;
        group.items.forEach((item, i) => {
            const active = group === NAV[0] && i === 0 ? 'active' : '';
            html += `<div class="nav-item ${active}" data-id="${item.id}">${item.label}</div>`;
        });
        html += '</div>';
    });
    nav.innerHTML = html;

    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', function () {
            document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
            this.classList.add('active');
            showSection(this.dataset.id);
        });
    });
}

// 显示内容
function showSection(id) {
    document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
    const section = document.getElementById(id);
    if (section) {
        section.classList.add('active');
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }
}

// 搜索
document.getElementById('search').addEventListener('input', function (e) {
    const term = e.target.value.toLowerCase();
    document.querySelectorAll('.nav-item').forEach(item => {
        item.style.display = item.textContent.toLowerCase().includes(term) ? 'block' : 'none';
    });
});

// 代码复制
function addCopyButtons() {
    document.querySelectorAll('.code').forEach(block => {
        const btn = document.createElement('button');
        btn.className = 'copy-btn';
        btn.textContent = '复制';
        btn.onclick = () => {
            navigator.clipboard.writeText(block.textContent).then(() => {
                btn.textContent = '已复制!';
                setTimeout(() => btn.textContent = '复制', 2000);
            });
        };
        block.appendChild(btn);
    });
}

// 初始化
renderNav();
showSection('overview');
addCopyButtons();
