// 当前激活的页面
let currentPage = null;

// 渲染导航
function renderNav() {
  const nav = document.getElementById('nav');
  let html = '';

  NAV_CONFIG.forEach(group => {
    html += `<div class="nav-group"><div class="nav-title">${group.group}</div>`;
    group.items.forEach((item, i) => {
      const active = group === NAV_CONFIG[0] && i === 0 ? 'active' : '';
      html += `<div class="nav-item ${active}" data-id="${item.id}" data-file="${item.file}">${item.label}</div>`;
    });
    html += '</div>';
  });

  nav.innerHTML = html;

  // 绑定点击事件
  document.querySelectorAll('.nav-item').forEach(item => {
    item.addEventListener('click', function () {
      document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
      this.classList.add('active');
      loadPage(this.dataset.file);
    });
  });
}

// 加载页面内容
async function loadPage(file) {
  const content = document.getElementById('content');

  try {
    content.innerHTML = '<div class="loading">加载中...</div>';
    const response = await fetch(file);

    if (!response.ok) {
      throw new Error('页面加载失败');
    }

    const html = await response.text();
    content.innerHTML = html;

    // 添加代码复制按钮
    addCopyButtons();

    // 滚动到顶部
    window.scrollTo({ top: 0, behavior: 'smooth' });

    currentPage = file;
    
    // 如果是预览页，初始化 IFrame
    if (file === 'pages/preview.html') {
      const iframe = document.getElementById('flutter_iframe');
      const loader = document.getElementById('iframe_loading');
      if (iframe) {
        // 使用相对路径访问编译好的 index.html
        iframe.src = 'flutter_web/index.html';
        iframe.onload = () => {
          iframe.style.visibility = 'visible';
          if (loader) loader.style.display = 'none';
        };
      }
    }
  } catch (error) {
    content.innerHTML = `<div class="card"><h3>❌ 加载失败</h3><p>${error.message || error || '发生未知错误'}</p></div>`;
  }
}

// 添加代码复制按钮
function addCopyButtons() {
  document.querySelectorAll('.code').forEach(block => {
    if (block.querySelector('.copy-btn')) return; // 已存在

    const btn = document.createElement('button');
    btn.className = 'copy-btn';
    btn.textContent = '复制';
    btn.onclick = () => {
      const code = block.textContent.replace('复制', '').trim();
      navigator.clipboard.writeText(code).then(() => {
        btn.textContent = '已复制!';
        setTimeout(() => btn.textContent = '复制', 2000);
      });
    };
    block.appendChild(btn);
  });
}

// 搜索功能
document.getElementById('search').addEventListener('input', function (e) {
  const term = e.target.value.toLowerCase();
  document.querySelectorAll('.nav-item').forEach(item => {
    const text = item.textContent.toLowerCase();
    item.style.display = text.includes(term) ? 'block' : 'none';
  });
});

// 初始化
renderNav();
loadPage('pages/overview.html');
