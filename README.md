# 生活选物商城（JavaWeb 购物系统）

一个使用传统 JavaWeb 技术栈实现的购物商城：前端为「生活选物」风格的前台商城，后端包含独立的 `/admin` 管理后台。项目基于 **JSP + Servlet + JDBC + JSTL + MySQL**，不依赖 Spring、Vue、React 或 Maven，适合作为 JavaWeb 课程设计、Servlet 学习与 JDBC 实践项目。

---

## 项目简介

商城商品涵盖电子产品、家电、服装鞋帽、图书等分类。普通用户可以浏览商品、搜索筛选、加入购物车、下单并完成模拟支付，也可以管理个人资料、收货地址和订单；管理员通过独立后台查看经营数据看板，维护商品、订单和用户。

前台视觉采用米白纸张底色、深墨绿文字、赤陶红点缀的编辑杂志风格；后台沿用同一套色彩体系，使用固定侧边栏与浅色内容区，通过独立样式文件与前台区分。

---

## 功能特性

### 前台商城

- 首页：品牌首屏、分类入口、精选商品、促销区块
- 商品列表与详情：关键词搜索、分类筛选、组合筛选、商品详情、库存展示
- 购物车：加入购物车（校验库存、同商品自动合并数量）、修改数量、删除、清空、合计金额
- 下单：购物车结算与「立即购买」两种模式，选择/使用默认收货地址，生成 `ORD + 时间戳 + 随机码` 订单号
- 订单：确认页、模拟支付（支付宝/微信）、订单列表、订单详情、待付款订单修改地址、取消订单并恢复库存
- 用户中心：注册（用户名/邮箱唯一性、邮箱与手机号格式校验）、登录、退出、个人资料、收货地址、修改密码、忘记密码（模拟邮件提示）
- 登录保护：购物车与部分页面需登录访问，登录后自动跳回原页面；会话 30 分钟超时
- 响应式布局：适配桌面端、平板和移动端

### 管理后台（`/admin`）

- 管理员登录与退出；连续失败 5 次锁定 60 秒；首次登录强制修改密码（新密码不少于 8 位）
- 数据看板：商品数、用户数、订单数、销售额、今日销售额、待付款订单、低库存商品、最近订单、近 7 天销售趋势
- 商品管理：搜索、分类筛选、库存/价格排序、分页、新增、编辑、图片上传（jpg/jpeg/png/webp，≤5MB，UUID 文件名）、删除（检查订单与购物车引用）
- 订单管理：订单号/用户名/状态/日期筛选、分页、订单详情、按规则流转状态、取消时恢复库存
- 用户管理：用户名/邮箱/手机号搜索、分页、用户详情、订单数与累计消费
- 权限拦截：`/admin/*` 统一由 `AdminFilter` 校验服务端 session，后台 Servlet 二次校验；改密前限制访问范围，后台页面禁用浏览器缓存

---

## 技术栈

| 分类 | 技术 |
|---|---|
| 后端 | Java 8、Servlet 3.1（注解注册）、JSP、JSTL/EL |
| 数据库 | MySQL 8、JDBC、PreparedStatement |
| 前端 | 原生 HTML、CSS、JavaScript |
| 服务器 | Apache Tomcat 9 |
| 开发工具 | IntelliJ IDEA / Eclipse |
| 构建方式 | 传统 Dynamic Web Project，非 Maven；依赖 JAR 已放在 `WEB-INF/lib` |

---

## 项目结构

```text
javaweb_shop/
├── src/com/shopping/
│   ├── controller/   # Servlet：前台（user/product/cart/order）与后台（Admin*）
│   ├── dao/          # JDBC 数据访问：User/Product/Cart/Order/OrderItem/Admin
│   ├── filter/       # 登录校验与管理员权限过滤器
│   ├── model/        # 实体类：User/Product/CartItem/Order/OrderItem
│   └── util/         # AdminAuthUtil：管理员身份与订单状态流转规则
├── WebContent/
│   ├── *.jsp         # 前台页面（首页、列表、详情、购物车、订单、用户中心等）
│   ├── admin/        # 后台页面与公共页头/侧边栏/页脚
│   ├── css/          # style.css（前台）、theme.css、admin.css
│   ├── js/           # theme.js（轻交互）、admin.js
│   ├── images/       # 商品图片
│   ├── WEB-INF/
│   │   ├── lib/      # Servlet/JSP API、JSTL、MySQL 驱动
│   │   ├── sql/      # shopping_db.sql：建表 + 示例数据
│   │   └── web.xml   # 字符编码、登录检查、错误页面配置
│   └── web/WEB-INF/  # 另一份 web.xml（IDE  facet 配置保留）
├── build/            # 编译与部署输出（生成物，无需手工修改）
└── README.md
```

---

## 快速开始

### 1. 环境要求

- JDK 8
- Apache Tomcat 9
- MySQL 8（脚本使用 `utf8mb4_0900_ai_ci` 排序规则）
- IntelliJ IDEA 或 Eclipse

### 2. 初始化数据库

项目自带完整备份脚本：

```text
WebContent/WEB-INF/sql/shopping_db.sql
```

先创建数据库，再导入脚本（脚本内含 `DROP TABLE`，**会覆盖同名表及其数据，请勿直接用于已有业务库**）：

```bash
mysql -uroot -p -e "CREATE DATABASE IF NOT EXISTS shopping_db DEFAULT CHARACTER SET utf8mb4;"
mysql -uroot -p shopping_db < WebContent/WEB-INF/sql/shopping_db.sql
```

脚本已包含 5 张表（`users`、`products`、`cart`、`orders`、`order_items`）、示例商品/订单/用户数据，以及管理员所需的 `role`、`must_change_password` 字段和初始管理员账号，**不需要再执行额外的迁移脚本**。

### 3. 修改数据库连接

配置位于 `src/com/shopping/dao/DBConnection.java`，默认值为：

```text
URL      : jdbc:mysql://localhost:3306/shopping_db
用户名   : root
密码     : 123456
```

请按本机 MySQL 环境修改；同时确认 MySQL 时区设置与驱动参数（`serverTimezone=UTC`）兼容。

### 4. 部署运行

以 IntelliJ IDEA 为例：

1. 打开项目根目录，确认 Project SDK 为 JDK 8，Web root 为 `WebContent`
2. 配置 Tomcat 9（Local），在 Deployment 中添加项目的 exploded war artifact
3. 可设置 Application context 为 `/javaweb_shop`（或保留 IDE 默认值）
4. 启动 Tomcat，访问：

```text
http://localhost:8080/javaweb_shop/            # 前台首页
http://localhost:8080/javaweb_shop/admin/login # 管理后台
```

若 Application context 为默认值，请将路径中的 `/javaweb_shop` 替换为实际上下文路径。

> 修改 Java 类后需要重新 Build / 重新部署 artifact；`build/` 目录是生成物，旧 `.class` 不会自动同步到运行中的 Tomcat。

### 5. 可用账号（来自示例数据）

| 入口 | 用户名 | 密码 | 说明 |
|---|---|---|---|
| 前台 | `test` | `c123456` | 普通用户，已有历史订单 |
| 前台 | `bao` / `admin123` | `q123456` / `123456p` | 普通用户账号 |
| 后台 | `admin` | `Admin@123` | 管理员，首次登录会强制修改密码 |

> 前台登录页没有管理员单选，后台请访问 `/admin/login`。`admin123` 只是普通用户名，不是管理员。

---

## 路由一览

| 路由 | 功能 |
|---|---|
| `/product` | 商品列表、分类、搜索、详情（`action=list/detail/search/category`） |
| `/user` | 注册、登录、退出、个人资料、收货地址、安全设置、用户名校验 |
| `/cart` | 购物车展示与增删改成（需登录） |
| `/order` | 订单确认、创建、支付、列表、详情、取消、修改地址 |
| `/forgot-password` | 忘记密码（模拟发送重置邮件） |
| `/admin`、`/admin/login` | 管理员登录 |
| `/admin/password` | 首次登录强制改密 |
| `/admin/logout` | 管理员退出 |
| `/admin/dashboard` | 数据看板 |
| `/admin/products` | 商品管理 |
| `/admin/orders` | 订单管理 |
| `/admin/users` | 用户管理 |
| `/fullOrderTest`、`/testOrderDAO`、`/testProductDAO` | 开发期自检入口，可按需访问 |

---

## 数据库说明

| 表 | 主要字段 | 说明 |
|---|---|---|
| `users` | `id`、`username`、`password`、`email`、`phone`、`address`、`created_at`、`role`、`must_change_password` | `role=ADMIN` 为管理员；`must_change_password=1` 触发强制改密 |
| `products` | `id`、`name`、`description`、`price`、`stock`、`category`、`image_url`、`created_at` | 前台按分类/关键词筛选，后台维护库存与价格 |
| `cart` | `id`、`user_id`、`product_id`、`quantity`、`added_at` | 同一用户对同一商品只保留一条记录 |
| `orders` | `id`、`order_number`、`user_id`、`total_amount`、`status`、`shipping_address`、`payment_method`、`created_at`、`updated_at` | `status` 为枚举，见下表 |
| `order_items` | `id`、`order_id`、`product_id`、`product_name`、`quantity`、`price`、`total_price` | `total_price` 是 MySQL 生成列：`price * quantity` |

订单状态及后台允许的流转：

| 状态 | 中文 | 可流转到 |
|---|---|---|
| `pending` | 待付款 | `processing`、`cancelled` |
| `processing` | 待发货 | `shipped`、`cancelled` |
| `shipped` | 已发货 | `delivered` |
| `delivered` | 已完成 | 终态 |
| `cancelled` | 已取消 | 终态 |

---

## 实现说明

- 数据库操作使用 `PreparedStatement`，SQL 参数不拼接
- 管理员身份以服务端 session 为准，不能通过 URL 参数伪造；后台关键 Servlet 做二次校验
- 后台写操作使用 POST，成功后重定向（PRG），减少刷新重复提交
- 后台 ID、页码、状态、日期参数均做服务端校验；分页参数有下限保护
- 删除商品前检查订单明细与购物车引用，被引用时禁止物理删除
- 图片上传限制格式与大小，文件名使用 UUID，保存到部署目录的 `images` 下
- 取消订单时恢复商品库存，历史订单金额不重新计算

---

## 已知限制

- 用户密码目前为明文存储（示例脚本即明文）；生产使用请改为 BCrypt/Argon2 等哈希方案
- 支付为项目内模拟流程，不接入真实支付渠道；忘记密码仅模拟提示，未真正发送邮件
- 订单创建为多次独立数据库写操作，异常时做简单回滚，未使用事务统一提交
- 用户管理为只读，未实现启用/禁用用户
- 后台上传图片保存在部署目录，重新构建 artifact 时请先备份 `images`
- 项目以学习与课程演示为目的，尚不具备生产环境所需的 CSRF 防护、操作日志、HTTPS 等措施

---

## 说明

本项目用于学习传统 JavaWeb 开发流程，覆盖 Servlet 路由、过滤器、权限控制、JDBC、JSP/JSTL、会话管理、分页查询与原生前端页面开发。欢迎按课程或个人需求继续扩展。
