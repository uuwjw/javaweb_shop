/* 管理员后台轻量交互：移动端侧边栏、二次确认、图片预览。不参与业务提交。 */
(function () {
    'use strict';

    function initSidebar() {
        var toggle = document.querySelector('.sidebar-toggle');
        var backdrop = document.querySelector('.admin-backdrop');

        if (toggle) {
            toggle.addEventListener('click', function () {
                document.body.classList.toggle('sidebar-open');
                var expanded = document.body.classList.contains('sidebar-open');
                toggle.setAttribute('aria-expanded', expanded ? 'true' : 'false');
            });
        }

        if (backdrop) {
            backdrop.addEventListener('click', function () {
                document.body.classList.remove('sidebar-open');
                if (toggle) {
                    toggle.setAttribute('aria-expanded', 'false');
                }
            });
        }

        // 桌面端点击导航后自动收起移动端侧边栏
        document.querySelectorAll('.admin-nav a').forEach(function (link) {
            link.addEventListener('click', function () {
                document.body.classList.remove('sidebar-open');
            });
        });
    }

    function initConfirm() {
        document.querySelectorAll('form[data-confirm]').forEach(function (form) {
            form.addEventListener('submit', function (event) {
                var message = form.getAttribute('data-confirm');
                if (message && !window.confirm(message)) {
                    event.preventDefault();
                }
            });
        });

        document.querySelectorAll('a[data-confirm]').forEach(function (link) {
            link.addEventListener('click', function (event) {
                var message = link.getAttribute('data-confirm');
                if (message && !window.confirm(message)) {
                    event.preventDefault();
                }
            });
        });
    }

    function initSubmitGuard() {
        // 表单提交后禁用提交按钮，避免重复点击造成重复数据
        document.querySelectorAll('form').forEach(function (form) {
            form.addEventListener('submit', function (event) {
                if (event.defaultPrevented) {
                    return;
                }
                var button = form.querySelector('button[type="submit"]');
                if (button) {
                    window.setTimeout(function () {
                        button.disabled = true;
                        button.classList.add('disabled');
                    }, 0);
                }
            });
        });
    }

    function initImagePreview() {
        document.querySelectorAll('input[type="file"][data-preview]').forEach(function (input) {
            input.addEventListener('change', function () {
                var selector = input.getAttribute('data-preview');
                var target = document.querySelector(selector);
                if (!target || !input.files || !input.files[0]) {
                    return;
                }
                target.src = URL.createObjectURL(input.files[0]);
            });
        });
    }

    function initAutoDismiss() {
        document.querySelectorAll('.admin-alert[data-autodismiss]').forEach(function (alert) {
            window.setTimeout(function () {
                alert.style.transition = 'opacity 0.4s ease';
                alert.style.opacity = '0';
                window.setTimeout(function () {
                    if (alert.parentNode) {
                        alert.parentNode.removeChild(alert);
                    }
                }, 420);
            }, 4200);
        });
    }

    document.addEventListener('DOMContentLoaded', function () {
        initSidebar();
        initConfirm();
        initSubmitGuard();
        initImagePreview();
        initAutoDismiss();
    });
})();
