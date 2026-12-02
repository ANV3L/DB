-- =====================================================================
-- Проверка триггеров sale_item:
--   trigger_check_sale_serial_exemplar (BEFORE) и
--   trigger_update_exemplar_after_sale (AFTER)
-- Идемпотентен: перед тестами удаляет остатки прошлых запусков,
-- в конце удаляет свои тестовые данные и восстанавливает статусы.
-- =====================================================================
SET search_path TO dhcp_store, public;

BEGIN;

-- ---------------------------------------------------------------------
-- 0. Очистка остатков прошлых запусков
-- ---------------------------------------------------------------------
DELETE FROM dhcp_store.sale_item WHERE sale_id IN (991, 992, 993);
DELETE FROM dhcp_store.sale      WHERE sale_id IN (991, 992, 993);
UPDATE dhcp_store.exemplar SET exemp_status = 'in_stock'
WHERE exemplar_id IN (10151, 10152);

-- ---------------------------------------------------------------------
-- 1. Тестовые продажи (sale_id вне диапазона сида 101..133)
-- ---------------------------------------------------------------------
INSERT INTO dhcp_store.sale
    (sale_id, order_id, build_id, sale_number, sale_date, customer_name, sale_cost, sale_status)
OVERRIDING SYSTEM VALUE VALUES
    (991, 1, 1, 'SALE-TEST-1', CURRENT_DATE, 'Тест', 0, 'completed'),
    (992, 1, 1, 'SALE-TEST-2', CURRENT_DATE, 'Тест', 0, 'completed'),
    (993, 1, 1, 'SALE-TEST-3', CURRENT_DATE, 'Тест', 0, 'cancelled')
ON CONFLICT (sale_id) DO NOTHING;

-- ---------------------------------------------------------------------
-- 2. Успешная продажа: 10151 должен стать sold (через AFTER-триггер)
-- ---------------------------------------------------------------------
DO $$
DECLARE
    v_status text;
BEGIN
    INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (991, 10151);
    SELECT exemp_status INTO v_status FROM dhcp_store.exemplar WHERE exemplar_id = 10151;
    IF v_status = 'sold' THEN
        RAISE NOTICE 'OK (успешная продажа -> sold): статус %', v_status;
    ELSE
        RAISE NOTICE 'FAIL (успешная продажа -> sold): статус %', v_status;
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- 3. Продажа со статусом cancelled не меняет статус экземпляра
-- ---------------------------------------------------------------------
DO $$
DECLARE
    v_status text;
BEGIN
    INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (993, 10152);
    SELECT exemp_status INTO v_status FROM dhcp_store.exemplar WHERE exemplar_id = 10152;
    IF v_status = 'in_stock' THEN
        RAISE NOTICE 'OK (cancelled не меняет статус): статус %', v_status;
    ELSE
        RAISE NOTICE 'FAIL (cancelled не меняет статус): статус %', v_status;
    END IF;
END $$;

UPDATE dhcp_store.exemplar SET exemp_status = 'in_stock' WHERE exemplar_id = 10151;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT * FROM (VALUES
            ('повторная продажа',      992,    10151,  'Экземпляр уже продан'),
            ('defective',              992,    10399,  'Нет экземпляра, который мог бы быть продан'),
            ('sold без продажи',       992,    10371,  'Нет экземпляра, который мог бы быть продан'),
            ('экземпляр не существует', 992,   999999, 'Не существует такого экземпляра'),
            ('продажа не существует',  999999, 10152,  'fk_sale_item_sale')
        ) AS c (case_name, sale_id, exemplar_id, expected)
    LOOP
        BEGIN
            EXECUTE format(
                'INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (%s, %s)',
                r.sale_id, r.exemplar_id);
            RAISE NOTICE 'FAIL (%): ошибки не было', r.case_name;
        EXCEPTION WHEN OTHERS THEN
            IF SQLERRM LIKE '%' || r.expected || '%' THEN
                RAISE NOTICE 'OK (%): %', r.case_name, SQLERRM;
            ELSE
                RAISE NOTICE 'FAIL (%): ожидали "%", получили "%"',
                    r.case_name, r.expected, SQLERRM;
            END IF;
        END;
    END LOOP;
END $$;

SELECT exemplar_id, exemp_status FROM dhcp_store.exemplar
WHERE exemplar_id IN (10151, 10152, 10399, 10371)
ORDER BY exemplar_id;

DELETE FROM dhcp_store.sale_item WHERE sale_id IN (991, 992, 993);
DELETE FROM dhcp_store.sale      WHERE sale_id IN (991, 992, 993);
UPDATE dhcp_store.exemplar SET exemp_status = 'in_stock'
WHERE exemplar_id IN (10151, 10152);

DO $$
BEGIN
    IF (SELECT count(*) FROM dhcp_store.sale WHERE sale_id IN (991, 992, 993)) = 0
       AND (SELECT count(*) FROM dhcp_store.sale_item WHERE sale_id IN (991, 992, 993)) = 0
       AND (SELECT exemp_status FROM dhcp_store.exemplar WHERE exemplar_id = 10151) = 'in_stock'
       AND (SELECT exemp_status FROM dhcp_store.exemplar WHERE exemplar_id = 10152) = 'in_stock'
    THEN
        RAISE NOTICE 'CLEANUP OK';
    ELSE
        RAISE NOTICE 'CLEANUP FAIL: остались тестовые данные';
    END IF;
END $$;

COMMIT;