-- SET search_path TO dhcp_store, public;

-- INSERT INTO dhcp_store.category (category_id, parent_category_id, cat_code, cat_name, cat_description) OVERRIDING SYSTEM VALUE VALUES
-- (1, NULL, 'CPU', 'Процессоры', 'Центральные процессоры для ПК и серверов'),
-- (2, NULL, 'GPU', 'Видеокарты', 'Графические ускорители'),
-- (3, NULL, 'RAM', 'Оперативная память', 'Модули памяти ПК'),
-- (4, NULL, 'MOBO', 'Материнские платы', 'Системные платы для сборки'),
-- (5, NULL, 'PSU', 'Блоки питания', 'Источники питания компонентов'),
-- (6, 3, 'RAM_DDR4', 'Оперативная память DDR4', 'Модули памяти стандарта DDR4'),
-- (7, 3, 'RAM_DDR5', 'Оперативная память DDR5', 'Модули памяти стандарта DDR5'),
-- (8, 4, 'MOBO_LGA1700', 'Материнские платы LGA1700', 'Плата под процессоры Intel Core (12-14 ген)'),
-- (9, 4, 'MOBO_AM5', 'Материнские платы AM5', 'Плата под процессоры AMD Ryzen (серии 7000 и выше)');

-- INSERT INTO dhcp_store.supplier (supplier_id, sup_name, contact_info, requisites, sup_status) OVERRIDING SYSTEM VALUE VALUES
-- (1, 'ООО "Двенашка"', 'panel@technotrade.ru', 'ИНН 1212121212 / КПП 770101001', 'active'),
-- (2, 'АО "Электроника №3"', 'info@elopt.ru', 'ИНН 7802987654 / КПП 780201001', 'active');

-- INSERT INTO dhcp_store.characteristic (characteristic_id, category_id, value_type, charac_name, is_required, unit) OVERRIDING SYSTEM VALUE VALUES
-- (1, 1, 'TEXT', 'Сокет', TRUE, NULL),
-- (2, 1, 'NUMERIC', 'TDP', TRUE, 'W'),
-- (3, 6, 'NUMERIC', 'Частота', TRUE, 'MHz'),
-- (4, 7, 'NUMERIC', 'Частота', TRUE, 'MHz');

-- INSERT INTO dhcp_store.compability_rule (rule_id, category_id, comp_name, argument_1, comparator, argument_2, related_category_id, comp_status) OVERRIDING SYSTEM VALUE VALUES
-- (1, 1, 'CPU_MOBO_SOCKET_CHECK', 'socket', '=', 'socket', 4, 'active');
-- SET search_path TO dhcp_store, public;

-- -- 0. Создаем корневую категорию для процессоров (иначе упадет fk_component_model_category)
-- INSERT INTO dhcp_store.category (category_id, cat_code, cat_name) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (1, 'CPU', 'Процессоры')
-- ON CONFLICT (category_id) DO NOTHING;

-- -- 0. Создаем поставщика (нужен для supply)
-- INSERT INTO dhcp_store.supplier (supplier_id, sup_name, contact_info, requisites, sup_status) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (1, 'ООО "ТехноПоставка"', 'supp@tech.ru', 'ИНН 7701234567', 'active')
-- ON CONFLICT (supplier_id) DO NOTHING;

-- -- 0. Создаем поставку (нужна для batch, чтобы не падало на foreign key)
-- INSERT INTO dhcp_store.supply (supply_id, supplier_id, arrival_date, total_cost, sup_status) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (1, 1, CURRENT_DATE - INTERVAL '3 months', 200000.00, 'delivered')
-- ON CONFLICT (supply_id) DO NOTHING;

-- -- 1. Создаем модель компонента
-- INSERT INTO dhcp_store.component_model (model_id, category_id, articul, comp_name, manufacturer, price, warranty_period) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (101, 1, 'ART-I7-14700K', 'Core i7-14700K', 'Intel', 38999.00, 36)
-- ON CONFLICT (model_id) DO NOTHING;

-- -- 2. Создаем партию
-- INSERT INTO dhcp_store.batch (batch_id, model_id, supply_id, arrival_date, quantity, batch_status, purchase_price, current_stock) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (501, 101, 1, CURRENT_DATE - INTERVAL '3 months', 5, 'received', 32000.00, 0)
-- ON CONFLICT (batch_id) DO NOTHING;

-- -- 3. Создаем 5 экземпляров
-- INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (1, 501, 'SN-14700K-001', CURRENT_DATE - INTERVAL '3 months', 'sold'),
-- (2, 501, 'SN-14700K-002', CURRENT_DATE - INTERVAL '3 months', 'sold'),
-- (3, 501, 'SN-14700K-003', CURRENT_DATE - INTERVAL '3 months', 'sold'),
-- (4, 501, 'SN-14700K-004', CURRENT_DATE - INTERVAL '3 months', 'sold'),
-- (5, 501, 'SN-14700K-005', CURRENT_DATE - INTERVAL '3 months', 'sold')
-- ON CONFLICT (exemplar_id) DO NOTHING;

-- -- 4. Вспомогательные данные для заказов и сборок
-- INSERT INTO dhcp_store.build_configuration (configuration_id, build_status) 
-- OVERRIDING SYSTEM VALUE VALUES (1, 'approved')
-- ON CONFLICT (configuration_id) DO NOTHING;

-- INSERT INTO dhcp_store.customer_order (order_id, cust_number, customer_name, cust_status) 
-- OVERRIDING SYSTEM VALUE VALUES 
-- (1, 'ORD-001', 'Иван Иванов', 'completed'),
-- (2, 'ORD-002', 'Петр Петров', 'completed'),
-- (3, 'ORD-003', 'Анна Смирнова', 'completed')
-- ON CONFLICT (order_id) DO NOTHING;

-- INSERT INTO dhcp_store.build (build_id, configuration_id, build_number, build_status) 
-- OVERRIDING SYSTEM VALUE VALUES 
-- (1, 1, 'BLD-001', 'completed'),
-- (2, 1, 'BLD-002', 'completed'),
-- (3, 1, 'BLD-003', 'completed')
-- ON CONFLICT (build_id) DO NOTHING;

-- -- 5. Продажи
-- INSERT INTO dhcp_store.sale (sale_id, order_id, build_id, sale_number, sale_date, customer_name, sale_cost, sale_status) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (101, 1, 1, 'SALE-001', CURRENT_DATE - INTERVAL '30 days', 'Иван Иванов', 38999.00, 'completed'),
-- (102, 2, 2, 'SALE-002', CURRENT_DATE - INTERVAL '20 days', 'Петр Петров', 38999.00, 'completed'),
-- (103, 3, 3, 'SALE-003', CURRENT_DATE - INTERVAL '10 days', 'Анна Смирнова', 38999.00, 'completed')
-- ON CONFLICT (sale_id) DO NOTHING;

-- -- 6. Элементы продаж
-- INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES 
-- (101, 1),
-- (101, 2),
-- (102, 3),
-- (102, 4),
-- (103, 5)
-- ON CONFLICT DO NOTHING;

-- -- 7. Гарантийные случаи
-- INSERT INTO dhcp_store.warranty_claim (claim_id, sale_id, build_id, exemplar_id, warr_number, warr_status, claim_date) 
-- OVERRIDING SYSTEM VALUE VALUES
-- (1, 101, 1, 1, 'WARR-001', 'resolved', CURRENT_DATE - INTERVAL '5 days')
-- ON CONFLICT (claim_id) DO NOTHING;

SET search_path TO dhcp_store, public;

-- =====================================================================
-- 0. СПРАВОЧНИКИ
-- =====================================================================
INSERT INTO dhcp_store.category (category_id, cat_code, cat_name)
OVERRIDING SYSTEM VALUE VALUES
(1, 'CPU', 'Процессоры'),
(2, 'GPU', 'Видеокарты')
ON CONFLICT (category_id) DO NOTHING;

INSERT INTO dhcp_store.supplier (supplier_id, sup_name, contact_info, requisites, sup_status)
OVERRIDING SYSTEM VALUE VALUES
(1, 'ООО "ТехноПоставка"', 'supp@tech.ru',  'ИНН 7701234567', 'active'),
(2, 'ООО "КомпМир"',       'sales@kmir.ru', 'ИНН 7802345678', 'active'),
(3, 'ООО "ГлобалХард"',    'info@gh.ru',    'ИНН 7703456789', 'active')
ON CONFLICT (supplier_id) DO NOTHING;

-- =====================================================================
-- 0.1 ПОСТАВКИ
-- Поставки 1-8, 10-12 в статусе delivered. Поставка 9 в статусе in_transit,
-- она не должна попасть в Query 4.
-- =====================================================================
INSERT INTO dhcp_store.supply (supply_id, supplier_id, arrival_date, total_cost, sup_status)
OVERRIDING SYSTEM VALUE VALUES
(1,  1, (CURRENT_DATE - INTERVAL '3 months')::date,  200000.00, 'delivered'),
(2,  2, (CURRENT_DATE - INTERVAL '2 months')::date,  360000.00, 'delivered'),
(3,  1, (CURRENT_DATE - INTERVAL '1 month')::date,   350000.00, 'delivered'),
(4,  2, (CURRENT_DATE - INTERVAL '10 days')::date,   280000.00, 'delivered'),
(5,  3, (CURRENT_DATE - INTERVAL '5 months')::date,  300000.00, 'delivered'),
(6,  3, (CURRENT_DATE - INTERVAL '4 months')::date,  300000.00, 'delivered'),
(7,  2, (CURRENT_DATE - INTERVAL '2 months')::date,  360000.00, 'delivered'),
(8,  1, (CURRENT_DATE - INTERVAL '6 months')::date,  200000.00, 'delivered'),
(9,  2, (CURRENT_DATE - INTERVAL '3 months')::date,  300000.00, 'in_transit'),
(10, 3, (CURRENT_DATE - INTERVAL '1 month')::date,   240000.00, 'delivered'),
(11, 1, (CURRENT_DATE - INTERVAL '7 months')::date,  100000.00, 'delivered'),
(12, 2, (CURRENT_DATE - INTERVAL '7 months')::date,  115000.00, 'delivered')
ON CONFLICT (supply_id) DO NOTHING;

-- =====================================================================
-- 1. МОДЕЛИ КОМПОНЕНТОВ
-- =====================================================================
INSERT INTO dhcp_store.component_model (model_id, category_id, articul, comp_name, manufacturer, price, warranty_period)
OVERRIDING SYSTEM VALUE VALUES
(101, 1, 'ART-I7-14700K',   'Core i7-14700K',    'Intel', 38999.00, 36),
(102, 1, 'ART-R7-7800X3D',  'Ryzen 7 7800X3D',   'AMD',   42999.00, 36),
(103, 2, 'ART-RTX-4070',    'GeForce RTX 4070',  'NVIDIA',54999.00, 36),
(104, 1, 'ART-I5-14600K',   'Core i5-14600K',    'Intel', 29999.00, 36),
(105, 2, 'ART-RX-7600',     'Radeon RX 7600',    'AMD',   27999.00, 24)   -- одна партия, в Query 4 не попадёт
ON CONFLICT (model_id) DO NOTHING;

-- =====================================================================
-- 2. ПАРТИИ
-- =====================================================================
INSERT INTO dhcp_store.batch (batch_id, model_id, supply_id, arrival_date, quantity, batch_status, purchase_price, current_stock)
OVERRIDING SYSTEM VALUE VALUES
-- Модель 101: 32000 -> 36000 (+12.5%) -> 35000 (-2.78%) -> 28000 (-20%)
(501, 101, 1, (CURRENT_DATE - INTERVAL '3 months')::date, 5,  'received', 32000.00, 0),
(502, 101, 2, (CURRENT_DATE - INTERVAL '2 months')::date, 10, 'received', 36000.00, 10),
(503, 101, 3, (CURRENT_DATE - INTERVAL '1 month')::date,  10, 'received', 35000.00, 10),
(504, 101, 4, (CURRENT_DATE - INTERVAL '10 days')::date,  10, 'received', 28000.00, 10),

-- Модель 102: 30000 -> 30000 (0%, NO_CHANGE) -> 36000 (+20%)
(511, 102, 5, (CURRENT_DATE - INTERVAL '5 months')::date, 10, 'received', 30000.00, 10),
(512, 102, 6, (CURRENT_DATE - INTERVAL '4 months')::date, 10, 'received', 30000.00, 10),
(513, 102, 7, (CURRENT_DATE - INTERVAL '2 months')::date, 10, 'received', 36000.00, 10),

-- Модель 103: 20000 -> [30000 в in_transit, исключается] -> 24000 (+20% к партии 521)
(521, 103, 8,  (CURRENT_DATE - INTERVAL '6 months')::date, 10, 'received', 20000.00, 10),
(522, 103, 9,  (CURRENT_DATE - INTERVAL '3 months')::date, 10, 'received', 30000.00, 10),
(523, 103, 10, (CURRENT_DATE - INTERVAL '1 month')::date,  10, 'received', 24000.00, 10),

-- Модель 104: две партии в один день, порядок по batch_id: 10000 -> 11500 (+15%)
(531, 104, 11, (CURRENT_DATE - INTERVAL '7 months')::date, 10, 'received', 10000.00, 10),
(532, 104, 12, (CURRENT_DATE - INTERVAL '7 months')::date, 10, 'received', 11500.00, 10),

-- Модель 105: единственная партия, предыдущей цены нет
(541, 105, 1,  (CURRENT_DATE - INTERVAL '2 months')::date, 10, 'received', 20000.00, 10)
ON CONFLICT (batch_id) DO NOTHING;

-- =====================================================================
-- 3. ЭКЗЕМПЛЯРЫ (партия 501)
-- =====================================================================
INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE VALUES
(1, 501, 'SN-14700K-001', (CURRENT_DATE - INTERVAL '3 months')::date, 'sold'),
(2, 501, 'SN-14700K-002', (CURRENT_DATE - INTERVAL '3 months')::date, 'sold'),
(3, 501, 'SN-14700K-003', (CURRENT_DATE - INTERVAL '3 months')::date, 'sold'),
(4, 501, 'SN-14700K-004', (CURRENT_DATE - INTERVAL '3 months')::date, 'sold'),
(5, 501, 'SN-14700K-005', (CURRENT_DATE - INTERVAL '3 months')::date, 'sold')
ON CONFLICT (exemplar_id) DO NOTHING;

-- =====================================================================
-- 4. КОНФИГУРАЦИИ, ЗАКАЗЫ, СБОРКИ
-- =====================================================================
INSERT INTO dhcp_store.build_configuration (configuration_id, build_status)
OVERRIDING SYSTEM VALUE VALUES (1, 'approved')
ON CONFLICT (configuration_id) DO NOTHING;

INSERT INTO dhcp_store.customer_order (order_id, cust_number, customer_name, cust_status)
OVERRIDING SYSTEM VALUE VALUES
(1, 'ORD-001', 'Иван Иванов',   'completed'),
(2, 'ORD-002', 'Петр Петров',   'completed'),
(3, 'ORD-003', 'Анна Смирнова', 'completed')
ON CONFLICT (order_id) DO NOTHING;

INSERT INTO dhcp_store.build (build_id, configuration_id, build_number, build_status)
OVERRIDING SYSTEM VALUE VALUES
(1, 1, 'BLD-001', 'completed'),
(2, 1, 'BLD-002', 'completed'),
(3, 1, 'BLD-003', 'completed')
ON CONFLICT (build_id) DO NOTHING;

-- =====================================================================
-- 5. ПРОДАЖИ
-- =====================================================================
INSERT INTO dhcp_store.sale (sale_id, order_id, build_id, sale_number, sale_date, customer_name, sale_cost, sale_status)
OVERRIDING SYSTEM VALUE VALUES
(101, 1, 1, 'SALE-001', (CURRENT_DATE - INTERVAL '30 days')::date, 'Иван Иванов',   38999.00, 'completed'),
(102, 2, 2, 'SALE-002', (CURRENT_DATE - INTERVAL '20 days')::date, 'Петр Петров',   38999.00, 'completed'),
(103, 3, 3, 'SALE-003', (CURRENT_DATE - INTERVAL '10 days')::date, 'Анна Смирнова', 38999.00, 'completed')
ON CONFLICT (sale_id) DO NOTHING;

-- =====================================================================
-- 6. ЭЛЕМЕНТЫ ПРОДАЖ
-- =====================================================================
INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES
(101, 1),
(101, 2),
(102, 3),
(102, 4),
(103, 5)
ON CONFLICT DO NOTHING;

-- =====================================================================
-- 7. ГАРАНТИЙНЫЕ СЛУЧАИ
-- =====================================================================
INSERT INTO dhcp_store.warranty_claim (claim_id, sale_id, build_id, exemplar_id, warr_number, warr_status, claim_date)
OVERRIDING SYSTEM VALUE VALUES
(1, 101, 1, 1, 'WARR-001', 'resolved', (CURRENT_DATE - INTERVAL '5 days')::date)
ON CONFLICT (claim_id) DO NOTHING;

-- =====================================================================
-- 7.1 ДОПОЛНИТЕЛЬНЫЕ МОДЕЛИ (для рейтинга в Query 5)
-- CPU: 101, 102, 104 (уже есть) + 106, 107
-- GPU: 103, 105 (уже есть) + 108, 109, 110
-- Модель 110 продаж не имеет, в Query 5 не попадёт
-- =====================================================================
INSERT INTO dhcp_store.component_model (model_id, category_id, articul, comp_name, manufacturer, price, warranty_period)
OVERRIDING SYSTEM VALUE VALUES
(106, 1, 'ART-R5-7600X',  'Ryzen 5 7600X',     'AMD',    24999.00, 36),
(107, 1, 'ART-I9-14900K', 'Core i9-14900K',    'Intel',  56999.00, 36),
(108, 2, 'ART-RTX-4060',  'GeForce RTX 4060',  'NVIDIA', 32999.00, 36),
(109, 2, 'ART-RX-7800XT', 'Radeon RX 7800 XT', 'AMD',    49999.00, 24),
(110, 2, 'ART-GT-1030',   'GeForce GT 1030',   'NVIDIA',  7999.00, 12)
ON CONFLICT (model_id) DO NOTHING;

-- По одной партии на новую модель: Query 4 не затрагивается (нет пар партий)
INSERT INTO dhcp_store.batch (batch_id, model_id, supply_id, arrival_date, quantity, batch_status, purchase_price, current_stock)
OVERRIDING SYSTEM VALUE VALUES
(551, 106, 1, (CURRENT_DATE - INTERVAL '8 months')::date, 20, 'received', 20000.00, 0),
(552, 107, 1, (CURRENT_DATE - INTERVAL '8 months')::date, 30, 'received', 48000.00, 0),
(553, 108, 1, (CURRENT_DATE - INTERVAL '8 months')::date, 20, 'received', 27000.00, 0),
(554, 109, 1, (CURRENT_DATE - INTERVAL '8 months')::date, 20, 'received', 42000.00, 0),
(555, 110, 1, (CURRENT_DATE - INTERVAL '8 months')::date, 20, 'received',  6000.00, 0)
ON CONFLICT (batch_id) DO NOTHING;

-- Модель -> партия, в которую добавляются экземпляры
DROP TABLE IF EXISTS pg_temp.model_batch;
CREATE TEMP TABLE model_batch (model_id INT, batch_id INT);
INSERT INTO model_batch VALUES
(101, 502), (102, 513), (103, 523), (104, 532), (105, 541),
(106, 551), (107, 552), (108, 553), (109, 554), (110, 555);

-- =====================================================================
-- 7.2 ПЛАН ПРОДАЖ
-- sale_id 104..133, order_id и build_id = sale_id - 100.
-- Экземпляры нумеруются так: exemplar_id = model_id*100 + k.
-- offset_k считается автоматически (накопленная сумма по модели).
-- =====================================================================
DROP TABLE IF EXISTS pg_temp.sale_plan;
CREATE TEMP TABLE sale_plan AS
WITH raw (sale_id, model_id, n_items, days_ago, sale_status) AS (
    VALUES
    -- Ryzen 7 7800X3D: 8 экз. / 6 продаж
    (104, 102, 2, 190, 'completed'), (105, 102, 2, 160, 'completed'),
    (106, 102, 1, 130, 'completed'), (107, 102, 1, 100, 'completed'),
    (108, 102, 1,  70, 'completed'), (109, 102, 1,  40, 'completed'),
    -- Core i5-14600K: 3 экз. / 2 продажи в периоде + 1 продажа 400 дней назад (вне периода)
    (110, 104, 2, 120, 'completed'), (111, 104, 1,  50, 'completed'),
    (112, 104, 1, 400, 'completed'),
    -- Ryzen 5 7600X: 6 экз. / 4 продажи
    (113, 106, 2, 180, 'completed'), (114, 106, 2, 140, 'completed'),
    (115, 106, 1,  90, 'completed'), (116, 106, 1,  45, 'completed'),
    -- Core i9-14900K: 10 экз. / 5 продаж
    (117, 107, 2, 200, 'completed'), (118, 107, 2, 165, 'completed'),
    (119, 107, 2, 120, 'completed'), (120, 107, 2,  80, 'completed'),
    (121, 107, 2,  35, 'completed'),
    -- GeForce RTX 4070: 7 экз. / 4 продажи
    (122, 103, 2, 175, 'completed'), (123, 103, 2, 135, 'completed'),
    (124, 103, 2,  95, 'completed'), (125, 103, 1,  55, 'completed'),
    -- Radeon RX 7600: 4 экз. / 1 продажа (одним документом)
    (126, 105, 4,  60, 'completed'),
    -- GeForce RTX 4060: 4 экз. / 3 продажи
    (127, 108, 2, 150, 'completed'), (128, 108, 1,  85, 'completed'),
    (129, 108, 1,  38, 'completed'),
    -- Radeon RX 7800 XT: 5 экз. / 3 продажи
    (130, 109, 2, 170, 'completed'), (131, 109, 2, 110, 'completed'),
    (132, 109, 1,  65, 'completed'),
    -- GT 1030: единственная продажа отменена -> модель не попадает в рейтинг
    (133, 110, 1,  25, 'cancelled')
)
SELECT r.*,
       SUM(r.n_items) OVER (PARTITION BY r.model_id ORDER BY r.sale_id) - r.n_items AS offset_k
FROM raw r;

-- =====================================================================
-- 7.3 ЗАКАЗЫ, СБОРКИ, ПРОДАЖИ
-- =====================================================================
INSERT INTO dhcp_store.customer_order (order_id, cust_number, order_date, customer_name, cust_status)
OVERRIDING SYSTEM VALUE
SELECT sp.sale_id - 100,
       'ORD-' || lpad((sp.sale_id - 100)::text, 3, '0'),
       CURRENT_DATE - sp.days_ago,
       'Клиент №' || (sp.sale_id - 100),
       CASE WHEN sp.sale_status = 'cancelled' THEN 'cancelled' ELSE 'completed' END
FROM sale_plan sp
ON CONFLICT (order_id) DO NOTHING;

INSERT INTO dhcp_store.build (build_id, configuration_id, build_number, build_date, build_status)
OVERRIDING SYSTEM VALUE
SELECT sp.sale_id - 100,
       1,
       'BLD-' || lpad((sp.sale_id - 100)::text, 3, '0'),
       CURRENT_DATE - sp.days_ago,
       'completed'
FROM sale_plan sp
ON CONFLICT (build_id) DO NOTHING;

INSERT INTO dhcp_store.sale (sale_id, order_id, build_id, sale_number, sale_date, customer_name, sale_cost, sale_status)
OVERRIDING SYSTEM VALUE
SELECT sp.sale_id,
       sp.sale_id - 100,
       sp.sale_id - 100,
       'SALE-' || lpad(sp.sale_id::text, 3, '0'),
       CURRENT_DATE - sp.days_ago,
       'Клиент №' || (sp.sale_id - 100),
       sp.n_items * cm.price,
       sp.sale_status
FROM sale_plan sp
JOIN dhcp_store.component_model cm ON cm.model_id = sp.model_id
ON CONFLICT (sale_id) DO NOTHING;

-- =====================================================================
-- 7.4 ЭКЗЕМПЛЯРЫ ПО ПЛАНУ ПРОДАЖ и ПОЗИЦИИ ПРОДАЖ
-- (экземпляр отменённой продажи возвращается на склад: in_stock)
-- =====================================================================
INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE
SELECT sp.model_id * 100 + sp.offset_k + g,
       mb.batch_id,
       'SN-' || sp.model_id || '-' || lpad((sp.offset_k + g)::text, 3, '0'),
       CURRENT_DATE - (sp.days_ago + 5),
       CASE WHEN sp.sale_status = 'completed' THEN 'sold' ELSE 'in_stock' END
FROM sale_plan sp
CROSS JOIN LATERAL generate_series(1, sp.n_items) AS g
JOIN model_batch mb ON mb.model_id = sp.model_id
ON CONFLICT (exemplar_id) DO NOTHING;

INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id)
SELECT sp.sale_id,
       sp.model_id * 100 + sp.offset_k + g
FROM sale_plan sp
CROSS JOIN LATERAL generate_series(1, sp.n_items) AS g
ON CONFLICT DO NOTHING;

-- =====================================================================
-- 7.5 ОСТАТКИ НА СКЛАДЕ (in_stock) + «шумовые» статусы
-- defective и reserved не должны попадать в current_stock
-- =====================================================================
INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE
SELECT st.model_id * 100 + 50 + g,
       mb.batch_id,
       'SN-' || st.model_id || '-S' || lpad(g::text, 2, '0'),
       CURRENT_DATE - 20,
       'in_stock'
FROM (VALUES (101, 3), (102, 6), (103, 1), (104, 0), (105, 4),
             (106, 2), (107, 5), (108, 0), (109, 2), (110, 7)) AS st (model_id, cnt)
CROSS JOIN LATERAL generate_series(1, st.cnt) AS g
JOIN model_batch mb ON mb.model_id = st.model_id
ON CONFLICT (exemplar_id) DO NOTHING;

INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE VALUES
(10399, 523, 'SN-103-D01', (CURRENT_DATE - 20)::date, 'defective'),
(10790, 552, 'SN-107-R01', (CURRENT_DATE - 20)::date, 'reserved')
ON CONFLICT (exemplar_id) DO NOTHING;

-- =====================================================================
-- 7.6 ГАРАНТИЙНЫЕ ОБРАЩЕНИЯ
-- Продажа и сборка берутся автоматически из sale_item.
-- Часть экземпляров имеет по 2 обращения (claims > warranty_exemplars).
-- claim_id 1 уже создан в секции 7, новые начинаются с 2.
-- =====================================================================
INSERT INTO dhcp_store.warranty_claim
    (claim_id, sale_id, build_id, exemplar_id, warr_number, warr_status, claim_date)
OVERRIDING SYSTEM VALUE
SELECT c.claim_id,
       si.sale_id,
       s.build_id,
       c.exemplar_id,
       'WARR-' || lpad(c.claim_id::text, 3, '0'),
       CASE c.claim_id % 3 WHEN 0 THEN 'resolved' WHEN 1 THEN 'in_progress' ELSE 'open' END,
       CURRENT_DATE - c.days_ago
FROM (
    SELECT 1 + ROW_NUMBER() OVER (ORDER BY v.exemplar_id, v.days_ago DESC) AS claim_id,
           v.exemplar_id,
           v.days_ago
    FROM (VALUES
        (1, 3), (2, 8),                                        -- 101: 2 экз., 3 обращения (вместе с WARR-001)
        (10201, 14), (10201, 4), (10202, 12), (10203, 9),      -- 102: 3 экз., 4 обращения
        (10601, 10),                                           -- 106: 1 экз., 1 обращение
        (10701, 20), (10701, 6), (10702, 15), (10703, 11), (10704, 7),  -- 107: 4 экз., 5 обращений
        (10301, 13), (10302, 5),                               -- 103: 2 экз., 2 обращения
        (10901, 16), (10902, 10), (10903, 2),                  -- 109: 3 экз., 3 обращения
        (10801, 9)                                             -- 108: 1 экз., 1 обращение
    ) AS v (exemplar_id, days_ago)
) c
JOIN dhcp_store.sale_item si ON si.exemplar_id = c.exemplar_id
JOIN dhcp_store.sale s       ON s.sale_id = si.sale_id
ON CONFLICT (claim_id) DO NOTHING;
-- =====================================================================
-- 7.7 ДАННЫЕ ДЛЯ QUERY 2 (нарушения жизненного цикла)
-- Ветка 1: sold без sale_item        -> экземпляры 10371, 10372
-- Ветка 2: в сборке без резерва      -> 10373 (BLD-002), 10375 (BLD-003), 10399 (BLD-001)
-- Контроль: в сборке с active резерв -> 10374 (не должен попасть в результат)
-- Экземпляры взяты из партии 523 (модель 103), id в свободном диапазоне 10371..10375.
-- =====================================================================
INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE VALUES
(10371, 523, 'SN-103-O01', (CURRENT_DATE - 60)::date, 'sold'),
(10372, 523, 'SN-103-O02', (CURRENT_DATE - 60)::date, 'sold'),
(10373, 523, 'SN-103-B01', (CURRENT_DATE - 20)::date, 'defective'),
(10374, 523, 'SN-103-B02', (CURRENT_DATE - 20)::date, 'reserved'),
(10375, 523, 'SN-103-B03', (CURRENT_DATE - 20)::date, 'written_off')
ON CONFLICT (exemplar_id) DO NOTHING;

-- Заказ, привязанный к конфигурации 1 (нужен для резерва)
INSERT INTO dhcp_store.customer_order (order_id, configuration_id, cust_number, customer_name, cust_status)
OVERRIDING SYSTEM VALUE VALUES
(900, 1, 'ORD-900', 'Тестовый заказ', 'processing')
ON CONFLICT (order_id) DO NOTHING;

-- Компонент конфигурации 1 (модель 103), на него ссылается резерв
INSERT INTO dhcp_store.configuration_component (component_id, configuration_id, model_id)
OVERRIDING SYSTEM VALUE VALUES
(1, 1, 103)
ON CONFLICT (component_id) DO NOTHING;

-- Сборки: все три относятся к конфигурации 1 (как в сиде)
INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES
(1, 10399),
(2, 10373),
(3, 10374),
(3, 10375)
ON CONFLICT (build_id, exemplar_id) DO NOTHING;

-- Резервы: 10374 имеет действующий резерв на заказ конфигурации 1 (контроль),
-- 10375 имеет резерв в статусе expired (не считается действующим)
INSERT INTO dhcp_store.exemplar_reservation (reservation_id, exemplar_id, component_id, order_id, validity_period, exemp_status)
OVERRIDING SYSTEM VALUE VALUES
(1, 10374, 1, 900, 30, 'active'),
(2, 10375, 1, 900, 30, 'expired')
ON CONFLICT (reservation_id) DO NOTHING;
DROP TABLE IF EXISTS pg_temp.sale_plan;
DROP TABLE IF EXISTS pg_temp.model_batch;

-- =====================================================================
-- 8. СИНХРОНИЗАЦИЯ IDENTITY-ПОСЛЕДОВАТЕЛЬНОСТЕЙ
-- OVERRIDING SYSTEM VALUE не двигает sequence. Без этого следующий INSERT
-- без явного id упадёт с duplicate key.
-- =====================================================================
SELECT setval(pg_get_serial_sequence('dhcp_store.category',          'category_id'),  (SELECT MAX(category_id)  FROM dhcp_store.category));
SELECT setval(pg_get_serial_sequence('dhcp_store.supplier',          'supplier_id'),  (SELECT MAX(supplier_id)  FROM dhcp_store.supplier));
SELECT setval(pg_get_serial_sequence('dhcp_store.supply',            'supply_id'),    (SELECT MAX(supply_id)    FROM dhcp_store.supply));
SELECT setval(pg_get_serial_sequence('dhcp_store.component_model',   'model_id'),     (SELECT MAX(model_id)     FROM dhcp_store.component_model));
SELECT setval(pg_get_serial_sequence('dhcp_store.batch',             'batch_id'),     (SELECT MAX(batch_id)     FROM dhcp_store.batch));
SELECT setval(pg_get_serial_sequence('dhcp_store.exemplar',          'exemplar_id'),  (SELECT MAX(exemplar_id)  FROM dhcp_store.exemplar));
SELECT setval(pg_get_serial_sequence('dhcp_store.build_configuration','configuration_id'), (SELECT MAX(configuration_id) FROM dhcp_store.build_configuration));
SELECT setval(pg_get_serial_sequence('dhcp_store.customer_order',    'order_id'),     (SELECT MAX(order_id)     FROM dhcp_store.customer_order));
SELECT setval(pg_get_serial_sequence('dhcp_store.build',             'build_id'),     (SELECT MAX(build_id)     FROM dhcp_store.build));
SELECT setval(pg_get_serial_sequence('dhcp_store.sale',              'sale_id'),      (SELECT MAX(sale_id)      FROM dhcp_store.sale));
SELECT setval(pg_get_serial_sequence('dhcp_store.warranty_claim',    'claim_id'),     (SELECT MAX(claim_id)     FROM dhcp_store.warranty_claim));
SELECT setval(pg_get_serial_sequence('dhcp_store.configuration_component', 'component_id'),
              (SELECT MAX(component_id) FROM dhcp_store.configuration_component));
SELECT setval(pg_get_serial_sequence('dhcp_store.exemplar_reservation', 'reservation_id'),
              (SELECT MAX(reservation_id) FROM dhcp_store.exemplar_reservation));