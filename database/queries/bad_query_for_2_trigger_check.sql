SET search_path TO dhcp_store, public;

BEGIN;

-- Тестовые продажи (sale_id вне диапазона сида 101..133)
INSERT INTO dhcp_store.sale
    (sale_id, order_id, build_id, sale_number, sale_date, customer_name, sale_cost, sale_status)
OVERRIDING SYSTEM VALUE VALUES
    (991, 1, 1, 'SALE-TEST-1', CURRENT_DATE, 'Тест', 0, 'completed'),
    (992, 1, 1, 'SALE-TEST-2', CURRENT_DATE, 'Тест', 0, 'completed'),
    (993, 1, 1, 'SALE-TEST-3', CURRENT_DATE, 'Тест', 0, 'cancelled');

-- 1. Успешная продажа: 10151 должен стать sold
INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (991, 10151);

-- 2. Негативные случаи: каждый должен дать свою ошибку
DO $$
BEGIN
    BEGIN
        INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (992, 10151);
        RAISE NOTICE 'FAIL (повторная продажа): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (повторная продажа): %', SQLERRM;
    END;

    BEGIN
        INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (992, 10399);
        RAISE NOTICE 'FAIL (defective): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (defective): %', SQLERRM;
    END;

    BEGIN
        INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (992, 999999);
        RAISE NOTICE 'FAIL (не существует): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (не существует): %', SQLERRM;
    END;
END $$;

-- 3. Продажа со статусом cancelled: статус экземпляра не меняется
INSERT INTO dhcp_store.sale_item (sale_id, exemplar_id) VALUES (993, 10152);

-- 4. Проверка результата
SELECT exemplar_id, exemp_status
FROM dhcp_store.exemplar
WHERE exemplar_id IN (10151, 10152, 10399, 999999);

SELECT si.sale_id, si.exemplar_id, s.sale_status
FROM dhcp_store.sale_item si
JOIN dhcp_store.sale s ON s.sale_id = si.sale_id
WHERE si.sale_id IN (991, 992, 993);

ROLLBACK;