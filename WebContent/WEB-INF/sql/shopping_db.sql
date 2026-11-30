/*
 Navicat Premium Data Transfer

 Source Server         : root
 Source Server Type    : MySQL
 Source Server Version : 80044 (8.0.44)
 Source Host           : localhost:3306
 Source Schema         : shopping_db

 Target Server Type    : MySQL
 Target Server Version : 80044 (8.0.44)
 File Encoding         : 65001

 Date: 30/11/2026 11:02:09
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for cart
-- ----------------------------
DROP TABLE IF EXISTS `cart`;
CREATE TABLE `cart`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `added_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  INDEX `product_id`(`product_id` ASC) USING BTREE,
  CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 53 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of cart
-- ----------------------------
INSERT INTO `cart` VALUES (43, 4, 31, 1, '2025-12-18 18:58:33');
INSERT INTO `cart` VALUES (47, 1, 40, 1, '2025-12-23 19:40:47');
INSERT INTO `cart` VALUES (49, 4, 40, 1, '2025-12-24 13:08:59');

-- ----------------------------
-- Table structure for order_items
-- ----------------------------
DROP TABLE IF EXISTS `order_items`;
CREATE TABLE `order_items`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `quantity` int NOT NULL,
  `price` decimal(10, 2) NOT NULL,
  `total_price` decimal(10, 2) GENERATED ALWAYS AS ((`price` * `quantity`)) STORED NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order_items_order_id`(`order_id` ASC) USING BTREE,
  INDEX `idx_order_items_product_id`(`product_id` ASC) USING BTREE,
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 27 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of order_items
-- ----------------------------
INSERT INTO `order_items` VALUES (1, 1, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (2, 2, 3, '华硕天选6Pro游戏本5Pro笔记本电脑独显5060电竞学生设计本', 1, 8099.00, DEFAULT);
INSERT INTO `order_items` VALUES (3, 2, 2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 1, 5499.00, DEFAULT);
INSERT INTO `order_items` VALUES (4, 3, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (5, 4, 2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 1, 5499.00, DEFAULT);
INSERT INTO `order_items` VALUES (6, 4, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (7, 5, 2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 1, 5499.00, DEFAULT);
INSERT INTO `order_items` VALUES (8, 6, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 3, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (9, 7, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (10, 8, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (11, 9, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 2, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (12, 10, 2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 1, 5499.00, DEFAULT);
INSERT INTO `order_items` VALUES (13, 11, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (14, 12, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (15, 13, 2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 1, 5499.00, DEFAULT);
INSERT INTO `order_items` VALUES (16, 13, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 3, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (17, 14, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (18, 15, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (19, 16, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (20, 17, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (21, 18, 4, 'Lenovo/联想小新AIR14笔记本电脑学生学习办公商务设计游戏本i5', 1, 3099.00, DEFAULT);
INSERT INTO `order_items` VALUES (22, 18, 1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', 1, 6346.00, DEFAULT);
INSERT INTO `order_items` VALUES (23, 19, 27, '宝厨好太太消毒柜', 1, 560.00, DEFAULT);
INSERT INTO `order_items` VALUES (24, 19, 26, 'JIA DIAN 美容院毛巾消毒柜', 1, 181.76, DEFAULT);
INSERT INTO `order_items` VALUES (25, 20, 21, 'iphone 17 promax', 1, 9999.00, DEFAULT);
INSERT INTO `order_items` VALUES (26, 20, 40, '《安踏KAI SPEED2 | 欧文先驱二代缓震回弹防滑实战专业低帮篮球鞋男》', 1, 441.51, DEFAULT);

-- ----------------------------
-- Table structure for orders
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `user_id` int NOT NULL,
  `total_amount` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `status` enum('pending','processing','shipped','delivered','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'pending',
  `shipping_address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `payment_method` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '֧????ʽ',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_number`(`order_number` ASC) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 22 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of orders
-- ----------------------------
INSERT INTO `orders` VALUES (1, 'ORD20251216231601E71325', 3, 6346.00, 'cancelled', '大王', NULL, '2025-12-16 15:16:01', '2025-12-16 15:16:01');
INSERT INTO `orders` VALUES (2, 'ORD202512162316276BD5A1', 3, 13598.00, 'cancelled', '大王', NULL, '2025-12-16 15:16:28', '2025-12-16 15:16:28');
INSERT INTO `orders` VALUES (3, 'ORD2025121623283632CF52', 3, 6346.00, 'cancelled', '<c:if test=\"true\">大王</c:if>', NULL, '2025-12-16 15:28:37', '2025-12-16 15:28:37');
INSERT INTO `orders` VALUES (4, 'ORD2025121623294014395B', 3, 11845.00, 'cancelled', '<c:if test=\"true\">大王</c:if>', NULL, '2025-12-16 15:29:41', '2025-12-16 15:29:41');
INSERT INTO `orders` VALUES (5, 'ORD202512162330102F85C5', 3, 5499.00, 'cancelled', '<c:if test=\"true\">大王</c:if>', NULL, '2025-12-16 15:30:10', '2025-12-16 15:30:10');
INSERT INTO `orders` VALUES (6, 'ORD202512162351196652F7', 3, 19038.00, 'cancelled', '大王', 'alipay', '2025-12-16 15:51:19', '2025-12-16 15:51:19');
INSERT INTO `orders` VALUES (7, 'ORD20251216235946101B2F', 3, 6346.00, 'cancelled', '大王', 'alipay', '2025-12-16 15:59:47', '2025-12-16 15:59:47');
INSERT INTO `orders` VALUES (8, 'ORD202512170000135D8812', 3, 6346.00, 'cancelled', '大王', 'alipay', '2025-12-16 16:00:14', '2025-12-16 16:00:14');
INSERT INTO `orders` VALUES (9, 'ORD2025121700102438C7FD', 3, 12692.00, 'processing', '大王', 'alipay', '2025-12-16 16:10:25', '2025-12-16 16:10:25');
INSERT INTO `orders` VALUES (10, 'ORD20251217002258BE3319', 3, 5499.00, 'processing', '大王', 'alipay', '2025-12-16 16:22:58', '2025-12-16 16:22:58');
INSERT INTO `orders` VALUES (11, 'ORD20251217162235EACFEC', 3, 6346.00, 'processing', '大王', 'alipay', '2025-12-17 08:22:35', '2025-12-17 08:22:35');
INSERT INTO `orders` VALUES (12, 'ORD20251217163849E77419', 3, 6346.00, 'cancelled', '大王', 'alipay', '2025-12-17 08:38:50', '2025-12-17 08:38:50');
INSERT INTO `orders` VALUES (13, 'ORD202512171714207EF80A', 3, 24537.00, 'processing', '大王', 'alipay', '2025-12-17 09:14:21', '2025-12-17 09:14:21');
INSERT INTO `orders` VALUES (14, 'ORD2025121717192450AA0D', 3, 6346.00, 'cancelled', '大王', 'alipay', '2025-12-17 09:19:24', '2025-12-17 09:19:24');
INSERT INTO `orders` VALUES (15, 'ORD2025121722304662873E', 3, 6346.00, 'processing', '大王', 'alipay', '2025-12-17 14:30:47', '2025-12-17 14:30:47');
INSERT INTO `orders` VALUES (16, 'ORD202512172244227B59D3', 3, 6346.00, 'cancelled', '大王', 'alipay', '2025-12-17 14:44:22', '2025-12-17 14:44:22');
INSERT INTO `orders` VALUES (17, 'ORD202512172250125B6134', 3, 6346.00, 'processing', '大王', 'alipay', '2025-12-17 14:50:13', '2025-12-17 14:50:13');
INSERT INTO `orders` VALUES (18, 'ORD20251217230330820059', 1, 9445.00, 'cancelled', '广东省广州市白云区', 'alipay', '2025-12-17 15:03:31', '2025-12-17 15:03:31');
INSERT INTO `orders` VALUES (19, 'ORD20251217230601417730', 1, 741.76, 'cancelled', '广东省广州市白云区', 'alipay', '2025-12-17 15:06:01', '2025-12-17 15:06:01');
INSERT INTO `orders` VALUES (20, 'ORD202512222217391987FF', 1, 10440.51, 'pending', '广东省广州市白云区', 'alipay', '2025-12-22 14:17:40', '2026-11-29 19:08:15');

-- ----------------------------
-- Table structure for products
-- ----------------------------
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `price` decimal(10, 2) NOT NULL,
  `stock` int NOT NULL,
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `image_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 44 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of products
-- ----------------------------
INSERT INTO `products` VALUES (1, 'Acer宏碁酷睿14代暗影骑士擎6 17满4060大学生游戏本', '宏碁暗影骑士擎6游戏本，酷睿14代处理器+满功耗4060显卡', 6346.00, 92, '电子产品', 'png1.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (2, '小米Redmi Book Pro16 2024英特尔酷睿Ultra学习办公轻薄笔记本电脑', 'Redmi Book Pro16轻薄本，英特尔酷睿Ultra处理器', 5499.00, 78, '电子产品', 'png2.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (3, '华硕天选6Pro游戏本5Pro笔记本电脑独显5060电竞学生设计本', '华硕天选6Pro游戏本，RTX5060独显', 8099.00, 60, '电子产品', 'png3.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (4, 'Lenovo/联想小新AIR14笔记本电脑学生学习办公商务设计游戏本i5', '联想小新AIR14轻薄本，i5处理器', 3099.00, 120, '电子产品', 'png4.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (5, '荣耀MagicBook Pro 14 全新酷睿Ultra处理器 笔记本电脑', '荣耀MagicBook Pro 14，全新酷睿Ultra处理器', 4559.00, 70, '电子产品', 'png5.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (6, 'Apple/苹果 MacBook Air 13英寸 M4 笔记本电脑2025新款', '2025款MacBook Air 13英寸，M4芯片', 4612.00, 50, '电子产品', 'png6.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (7, '机械革命 蛟龙15K R7-8745H RTX4050 新品笔记本电脑游戏本', '机械革命蛟龙15K游戏本，R7-8745H+RTX4050', 5099.00, 90, '电子产品', 'png7.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (8, 'Hasee/神舟 战神S8 QNLXS02独显直连4060吃鸡电竞笔记本电脑', '神舟战神S8电竞本，独显直连RTX4060', 5088.00, 40, '电子产品', 'png8.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (9, 'HP惠普暗影精灵11 光影精灵11暗夜精灵11 RTX5060学生电脑游戏本', '惠普暗影精灵11游戏本，RTX5060显卡', 6999.00, 75, '电子产品', 'png9.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (10, '联想拯救者R9000P 2025 AI元启 RTX5060 电竞游戏本', '联想拯救者R9000P 2025款，AI元启+RTX5060', 9499.00, 30, '电子产品', 'png10.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (11, '机械革命极光X潮玩版2025款 RTX5060 2.5K 180H高刷游戏本电脑', '机械革命极光X潮玩版，2.5K 180Hz高刷屏', 6099.00, 55, '电子产品', 'png11.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (12, '七彩虹隐星G15/G16酷睿i5-13420 RTX5060独显15.6英寸电竞游戏本', '七彩虹隐星G15/G16电竞本，i5-13420+RTX5060', 6544.00, 45, '电子产品', 'png12.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (13, 'Dell戴尔游匣G15八核独显游戏本i5/i7高配游侠G3G5电竞笔记本电脑', '戴尔游匣G15游戏本，八核处理器+独显', 4199.00, 85, '电子产品', 'png13.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (14, 'MSI/微星泰坦16AI/17 PTX 5070笔记本电脑游戏本锐龙U9', '微星泰坦16AI/17游戏本，锐龙U9+PTX5070', 9188.00, 20, '电子产品', 'png14.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (15, '玩家国度华硕rog败家之眼魔霸新锐2025酷睿版8plus枪神9游戏本', '华硕ROG魔霸新锐2025酷睿版，旗舰游戏本', 7599.00, 25, '电子产品', 'png15.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (16, '红米K90 Pro Max 旗舰性能手机', '红米K90 Pro Max智能手机，骁龙8 Gen3处理器+2K 144Hz高刷屏', 3999.00, 100, '电子产品', 'redmi.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (17, 'iQOO 15 电竞游戏手机', 'iQOO 15电竞手机，天玑9400芯片+16GB超大运存', 3599.00, 120, '电子产品', 'ipoo15.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (18, '华为Mate 80 鸿蒙旗舰手机', '华为Mate 80智能手机，麒麟9010芯片+鸿蒙5.0系统', 4699.00, 80, '电子产品', 'huaweimate80.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (19, '荣耀 500 pro', '荣耀 500 Pro 智能手机，骁龙 8 Gen4 处理器 + 2.5K 165Hz 曲面屏 + 512GB 存储', 4299.00, 100, '电子产品', 'honor.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (20, '一加 ace 6', '一加 Ace 6 性能手机，天玑 9500 芯片 + 18GB 运存 + 100W 闪充', 2599.00, 90, '电子产品', 'oneplusace6.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (21, 'iphone 17 promax', 'iPhone 17 Pro Max 旗舰手机，A19 Pro 芯片 + iOS 19 系统 + 2TB 超大存储', 9999.00, 59, '电子产品', 'iphone.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (22, 'oppo find x9 pro', 'OPPO Find X9 Pro 影像旗舰，骁龙 8 Gen4 + 哈苏专业影像 + 2K 120Hz 屏', 5299.00, 75, '电子产品', 'oppo.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (23, 'vivo x300', 'vivo X300 智能手机，天玑 9500 + 芯片 + 蔡司影像 + 5G 全网通', 3959.00, 110, '电子产品', 'vivo.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (24, 'xiaomi 17promax', '小米 17 Pro Max 旗舰手机，骁龙 8 Gen4 Ultra+2K 144Hz 高刷屏 + 1TB 存储', 4999.00, 85, '电子产品', 'xiaomi.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (25, '三星S22 Ultra', '三星S22 Ultra旗舰手机，骁龙8 Gen1芯片 + 2K 120Hz自适应屏 + 12GB + 256GB存储', 5699.00, 100, '电子产品', 'samsung.jpg', '2025-12-14 23:38:24');
INSERT INTO `products` VALUES (26, 'JIA DIAN 美容院毛巾消毒柜', '美容院毛巾消毒柜紫外线商用立式拖鞋衣服玩具家用理发店保洁柜，78L容量+2层架+臭氧+紫外线消毒+自动断电定时智能', 181.76, 101, '家电', 'png16.jpg', '2025-12-17 23:04:45');
INSERT INTO `products` VALUES (27, '宝厨好太太消毒柜', 'B6系列宝厨好太太消毒柜家用小型免沥水烘干大容量餐厅商用厨房高温消毒，120L四层架+大触屏操控+上下室独立控制+上层臭氧+中温保洁+下层125°红外高温消毒', 560.00, 50, '家电', 'png17.jpg', '2025-12-17 23:04:45');
INSERT INTO `products` VALUES (28, '美的电吹风机', '美的电吹风机家用大风力负离子护发速干大功率风筒折叠宿舍用学生（FZ201折叠款），5千万负离子护发+1800W功率+22m/s风速+3种风温2档风速', 66.00, 60, '家电', 'png18.jpg', '2025-12-17 23:04:45');
INSERT INTO `products` VALUES (29, '小米烧水壶N1', '小米烧水壶N1家用大容量电热水壶米家保温热水壶不锈钢泡茶开水壶，304不锈钢内胆+高品质灵敏温控器+1500W大功率+大按键设计', 68.00, 30, '家电', 'png19.jpg', '2025-12-17 23:04:45');
INSERT INTO `products` VALUES (30, '美的电饭煲', '美的电饭煲家用多功能微压电饭锅3到4人官方正品小米粥饭煲，大面板彩屏设计+不粘内胆+24小时预约+一键快煮饭', 118.15, 30, '家电', 'png20.jpg', '2025-12-17 23:04:45');
INSERT INTO `products` VALUES (31, '平凡的世界全三册', '路遥平凡的世界书籍小说畅销书全3册阅读名著人生茅盾', 25.30, 100, '图书', 'png21.jpg', '2025-12-18 18:54:14');
INSERT INTO `products` VALUES (32, '《活着》余华正版书籍', '余华经典长篇小说，讲述了福贵一生的起落浮沉，在苦难与坚韧中诠释生命的意义，是中国当代文学的标杆之作', 7.90, 300, '图书', 'png22.jpg', '2025-12-20 23:16:17');
INSERT INTO `products` VALUES (33, '《月亮与六便士》正版书籍', '毛姆经典代表作精装无删减版，以画家高更为原型，讲述了一个中年银行家抛弃世俗生活，追逐艺术理想的传奇故事，深刻探讨理想与现实的冲突', 19.90, 100, '图书', 'png23.jpg', '2025-12-20 23:16:17');
INSERT INTO `products` VALUES (34, '《完美世界》小说全套', '辰东扛鼎之作东方玄幻小说，架构了恢弘壮阔的荒域世界，主角石昊从少年起一路披荆斩棘、逆天成长，充满热血激战与奇幻冒险情节', 26.20, 66, '图书', 'png24.jpg', '2025-12-20 23:16:17');
INSERT INTO `products` VALUES (35, '《明朝那些事儿》1-9册', '当年明月著白话明史通俗畅销书，以幽默风趣的笔法，从朱元璋起兵到明朝灭亡，全景式展现三百年间的朝堂风云与历史人物浮沉', 25.71, 200, '图书', 'png25.jpg', '2025-12-20 23:16:17');
INSERT INTO `products` VALUES (36, '《杨幂同款可爱小熊护耳帽女冬季加厚保暖针织毛线帽大头围毛绒帽子》', '杨幂同款可爱小熊护耳帽女冬季加厚保暖针织毛线帽大头围毛绒帽子', 34.31, 100, '服装鞋帽', 'png26.jpg', '2025-12-20 23:16:51');
INSERT INTO `products` VALUES (37, '《可爱小熊毛绒绒针织帽子女冬季加厚保暖套头帽仿皮草大头围毛线帽》', '可爱小熊毛绒绒针织帽子女冬季加厚保暖套头帽仿皮草大头围毛线帽', 48.80, 200, '服装鞋帽', 'png27.jpg', '2025-12-20 23:16:51');
INSERT INTO `products` VALUES (38, '《欧货男士高端刺绣破洞卫衣2025新款加绒加厚秋冬潮牌轻奢长袖上衣》', '欧货男士高端刺绣破洞卫衣2025新款加绒加厚秋冬潮牌轻奢长袖上衣', 139.00, 100, '服装鞋帽', 'png28.jpg', '2025-12-20 23:16:51');
INSERT INTO `products` VALUES (39, '《灰色毛呢外套女2025年春秋新款宽松休闲赫本风白鸭绒韩版正肩大衣》', '灰色毛呢外套女2025年春秋新款宽松休闲赫本风白鸭绒韩版正肩大衣', 208.62, 100, '服装鞋帽', 'png29.jpg', '2025-12-20 23:16:51');
INSERT INTO `products` VALUES (40, '《安踏KAI SPEED2 | 欧文先驱二代缓震回弹防滑实战专业低帮篮球鞋男》', '安踏KAI SPEED2 | 欧文先驱二代缓震回弹防滑实战专业低帮篮球鞋男', 300.00, 100, '服装鞋帽', 'png30.jpg', '2025-12-20 23:16:51');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'USER',
  `must_change_password` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE,
  UNIQUE INDEX `email`(`email` ASC) USING BTREE,
  INDEX `idx_users_role`(`role` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'test', 'c123456', '6721422@qq.com', '15627482464', '广东省广州市白云区', '2025-12-13 16:34:46', 'USER', 0);
INSERT INTO `users` VALUES (2, 'bao', 'q123456', '432144111@qq.com', '16728329862', '北京市海淀区五月华庭', '2025-12-13 16:54:14', 'USER', 0);
INSERT INTO `users` VALUES (3, 'admin123', '123456p', '2561470226@qq.com', '17875224969', '大王', '2025-12-16 23:15:51', 'USER', 0);
INSERT INTO `users` VALUES (4, 'admin', 'Admin@123', '1700555073@qq.com', '', '广州市从化区', '2025-12-18 18:45:10', 'ADMIN', 1);

SET FOREIGN_KEY_CHECKS = 1;
