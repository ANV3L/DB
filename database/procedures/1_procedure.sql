CREATE OR REPLACE PROCEDURE dhcp_store.reserve_components_for_order(pOrderId INT)
LANGUAGE plpgsql
AS $$
DECLARE
    pConfigurationId INT;
    i RECORD;
    pExemplarId INT;
BEGIN
    SELECT co.configuration_id
    INTO pConfigurationId
    FROM dhcp_store.customer_order co
    WHERE co.order_id = pOrderId
    FOR UPDATE; -- блокирует строку

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заказ не найден';
    END IF;

    FOR i IN
        SELECT cc.component_id, cc.model_id
        FROM dhcp_store.configuration_component cc
        WHERE cc.configuration_id = pConfigurationId
        ORDER BY cc.component_id
    LOOP
        SELECT ex.exemplar_id
        INTO pExemplarId
        FROM dhcp_store.exemplar ex
        JOIN dhcp_store.batch b ON b.batch_id = ex.batch_id
        WHERE b.model_id = i.model_id AND
            ex.exemp_status = 'in_stock'
        ORDER BY ex.arrival_date -- отдаю приоритет поступившим раньше
        LIMIT 1
        FOR UPDATE OF ex SKIP LOCKED; -- блокируем экземпляр,
        -- если его заблокировали, то ищем другой

        IF NOT FOUND THEN
            -- при отсутствии хотя бы одного необходимого компонента
            -- не должна оставлять частично сформированный резерв,
            -- поскольку вызов исключения откатывает изменения
            RAISE EXCEPTION 'Нет доступного экземпляра';
        END IF;

        INSERT INTO dhcp_store.exemplar_reservation
            (exemplar_id, component_id, order_id, validity_period, exemp_status)
        VALUES
            (pExemplarId, i.component_id, pOrderId, 30, 'active');

        UPDATE dhcp_store.exemplar -- резервируем экземпляр
        SET exemp_status = 'reserved'
        WHERE exemplar_id = pExemplarId;
    END LOOP;

    UPDATE dhcp_store.customer_order -- перевожу заказ в состояние обработки
    SET cust_status = 'processing'
    WHERE order_id = pOrderId;

END;
$$;