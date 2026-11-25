CREATE OR REPLACE FUNCTION dhcp_store.check_permissibility_of_installation()
RETURNS trigger -- Говорим, что это именно триггер
LANGUAGE plpgsql
AS $$
DECLARE
    t_configuration_id INT;
    t_configuration_status VARCHAR(20);
    t_model_id INT;
    t_exemplar_status VARCHAR(20);
    t_build_number VARCHAR(80);
BEGIN    
    SELECT bc.configuration_id, bc.build_status, 
        ba.model_id, ex.exemp_status
    INTO t_configuration_id, t_configuration_status,
        t_model_id, t_exemplar_status
    FROM dhcp_store.build b
    JOIN dhcp_store.build_configuration bc ON bc.configuration_id = b.configuration_id
    JOIN dhcp_store.exemplar ex ON ex.exemplar_id = NEW.exemplar_id
    JOIN dhcp_store.batch ba ON ba.batch_id = ex.batch_id
    WHERE b.build_id = NEW.build_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Сборка, экземпляр или конфигурация не найдена';
    END IF;

    -- выбранный экземпляр соответствует конфигурации

    IF t_configuration_status IS DISTINCT FROM 'approved' THEN
        RAISE EXCEPTION 'Конфигурация не согласована';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM dhcp_store.configuration_component cc
        WHERE cc.configuration_id = t_configuration_id AND
            cc.model_id = t_model_id
    ) THEN 
        RAISE EXCEPTION 'Модель экземпляра не входит в конфигурацию';
    END IF;

    -- Доступен для использования

    IF t_exemplar_status = 'in_stock' THEN NULL;
    ELSIF t_exemplar_status = 'reserved' AND EXISTS (
        SELECT 1
        FROM dhcp_store.exemplar_reservation er
        JOIN dhcp_store.customer_order co ON co.order_id = er.order_id
        WHERE er.exemplar_id = NEW.exemplar_id AND
        er.exemp_status = 'active' AND
        co.configuration_id = t_configuration_id
    ) THEN NULL;
    ELSE
        RAISE EXCEPTION 'Экземпляр не доступен';
    END IF;

    -- Не участвует в другой незавершенной сборке
    SELECT b.build_number
    INTO t_build_number
    FROM dhcp_store.build_item bi
    JOIN dhcp_store.build b ON b.build_id = bi.build_id
    WHERE bi.exemplar_id = NEW.exemplar_id AND
        bi.build_id <> NEW.build_id AND
        b.build_status <> 'completed'
    LIMIT 1;
    IF FOUND THEN
        RAISE EXCEPTION 'Экземпляр участвует уже в другой сборке';
    END IF;

    RETURN NEW;

END
$$;

CREATE TRIGGER trigger_check_permissibility_of_installation
BEFORE INSERT OR UPDATE OF build_id, exemplar_id ON dhcp_store.build_item
FOR EACH ROW
EXECUTE FUNCTION dhcp_store.check_permissibility_of_installation();