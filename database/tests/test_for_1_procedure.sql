\set ON_ERROR_STOP on
SET search_path TO dhcp_store, public;

BEGIN;

DELETE FROM dhcp_store.exemplar_reservation WHERE order_id = 900;
UPDATE dhcp_store.customer_order SET cust_status = 'new' WHERE order_id = 900;
UPDATE dhcp_store.exemplar SET exemp_status = 'in_stock' WHERE exemplar_id = 10374;

INSERT INTO dhcp_store.configuration_component (component_id, configuration_id, model_id)
OVERRIDING SYSTEM VALUE VALUES (9001, 1, 108);

DO $$
BEGIN
    CALL dhcp_store.reserve_components_for_order(900);
    RAISE NOTICE 'FAIL (нет компонента): ошибки не было';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '%Нет доступного экземпляра%' THEN
        RAISE NOTICE 'OK (нет компонента): %', SQLERRM;
    ELSE
        RAISE NOTICE 'FAIL (нет компонента): ожидали "Нет доступного экземпляра", получили "%"', SQLERRM;
    END IF;
END $$;

DO $$
DECLARE
    v_res  INT;
    v_stat VARCHAR(20);
    v_ex   VARCHAR(20);
BEGIN
    SELECT COUNT(*) INTO v_res FROM dhcp_store.exemplar_reservation WHERE order_id = 900;
    SELECT cust_status INTO v_stat FROM dhcp_store.customer_order WHERE order_id = 900;
    SELECT exemp_status INTO v_ex FROM dhcp_store.exemplar WHERE exemplar_id = 10374;

    IF v_res = 0 AND v_stat = 'new' AND v_ex = 'in_stock' THEN
        RAISE NOTICE 'OK (откат): резервов 0, статус заказа new, 10374 in_stock';
    ELSE
        RAISE NOTICE 'FAIL (откат): резервов %, статус заказа %, 10374 %', v_res, v_stat, v_ex;
    END IF;
END $$;

DELETE FROM dhcp_store.configuration_component WHERE component_id = 9001;

DO $$
BEGIN
    CALL dhcp_store.reserve_components_for_order(900);
    RAISE NOTICE 'OK (успех): процедура выполнилась';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'FAIL (успех): %', SQLERRM;
END $$;

DO $$
DECLARE
    v_res   INT;
    v_stat  VARCHAR(20);
    v_ex    VARCHAR(20);
    v_ex_id INT;
BEGIN
    SELECT COUNT(*), MIN(exemplar_id) INTO v_res, v_ex_id
    FROM dhcp_store.exemplar_reservation WHERE order_id = 900;
    SELECT cust_status INTO v_stat FROM dhcp_store.customer_order WHERE order_id = 900;
    SELECT exemp_status INTO v_ex FROM dhcp_store.exemplar WHERE exemplar_id = v_ex_id;

    IF v_res = 1 AND v_ex = 'reserved' AND v_stat = 'processing' THEN
        RAISE NOTICE 'OK (результат): 1 резерв на экземпляр %, статус reserved, заказ processing', v_ex_id;
    ELSE
        RAISE NOTICE 'FAIL (результат): резервов %, экземпляр %, его статус %, статус заказа %',
            v_res, v_ex_id, v_ex, v_stat;
    END IF;
END $$;
ROLLBACK;