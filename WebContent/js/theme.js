/* 生活选物商城 · 轻交互脚本
   仅处理导航下拉、加入购物车提示、移动端滚动，不参与任何业务提交逻辑 */
(function () {
    'use strict';

    function showToast(message) {
        if (!message) return;
        var stack = document.querySelector('.toast-stack');
        if (!stack) {
            stack = document.createElement('div');
            stack.className = 'toast-stack';
            document.body.appendChild(stack);
        }
        var toast = document.createElement('div');
        toast.className = 'toast';
        var dot = document.createElement('span');
        dot.className = 'toast-dot';
        toast.appendChild(dot);
        toast.appendChild(document.createTextNode(message));
        stack.appendChild(toast);
        requestAnimationFrame(function () {
            toast.classList.add('show');
        });
        setTimeout(function () {
            toast.classList.remove('show');
            setTimeout(function () {
                if (toast.parentNode) {
                    toast.parentNode.removeChild(toast);
                }
            }, 300);
        }, 2600);
    }

    window.showToast = showToast;

    function initDropdowns() {
        document.querySelectorAll('.user-dropdown').forEach(function (dropdown) {
            var trigger = dropdown.querySelector('.user-link');
            var menu = dropdown.querySelector('.user-dropdown-menu');
            if (!trigger || !menu) return;
            trigger.addEventListener('click', function (e) {
                e.preventDefault();
                var isOpen = dropdown.classList.toggle('open');
                menu.style.display = isOpen ? 'block' : 'none';
            });
            document.addEventListener('click', function (e) {
                if (!dropdown.contains(e.target)) {
                    dropdown.classList.remove('open');
                    menu.style.display = 'none';
                }
            });
        });
    }

    function initAddToCartToast() {
        var forms = document.querySelectorAll('form');
        forms.forEach(function (form) {
            var actionInput = form.querySelector('input[name="action"]');
            if (!actionInput || actionInput.value !== 'add') return;
            form.addEventListener('submit', function () {
                sessionStorage.setItem('shopToast', '已加入购物车');
            });
        });
    }

    document.addEventListener('DOMContentLoaded', function () {
        initDropdowns();
        initAddToCartToast();

        var pending = sessionStorage.getItem('shopToast');
        if (pending) {
            sessionStorage.removeItem('shopToast');
            showToast(pending);
        }
    });
})();
