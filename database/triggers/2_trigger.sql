CREATE OR REPLACE FUNCTION dhcp_store.check_sale_serial_exemplar()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    t_exemplar_status VARCHAR(20);
    t_prev_sale VARCHAR(80);
BEGIN
    -- экземпляр может быть продан

    SELECT ex.exemp_status
    INTO t_exemplar_status
    FROM dhcp_store.exemplar ex
    WHERE ex.exemplar_id = NEW.exemplar_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Не существует такого экземпляра';
    END IF;

    IF t_exemplar_status NOT IN ('in_stock', 'reserved')
    THEN RAISE EXCEPTION 'Нет экземпляра, который мог бы быть продан';
    END IF;

    -- экземпляр не был реализован другому клиенту

    SELECT s.sale_number
    INTO t_prev_sale
    FROM dhcp_store.sale_item si
    JOIN dhcp_store.sale s ON s.sale_id = si.sale_id
    WHERE si.exemplar_id = NEW.exemplar_id AND
        si.sale_id <> NEW.sale_id AND
        s.sale_status = 'completed'
    LIMIT 1;

    IF FOUND THEN 
        RAISE EXCEPTION 'Экземпляр уже продан';
    END IF;

    RETURN NEW;


END;
$$;

CREATE TRIGGER trigger_check_sale_serial_exemplar
BEFORE INSERT ON dhcp_store.sale_item
FOR EACH ROW
EXECUTE FUNCTION dhcp_store.check_sale_serial_exemplar();

CREATE OR REPLACE FUNCTION dhcp_store.update_exemplar_after_sale()
RETURNS trigger 
LANGUAGE plpgsql
AS $$
DECLARE
    t_sale_status VARCHAR(80);
BEGIN
    SELECT s.sale_status
    INTO t_sale_status
    FROM dhcp_store.sale s
    WHERE s.sale_id = NEW.sale_id;

    IF t_sale_status = 'completed' THEN
        UPDATE dhcp_store.exemplar
            SET exemp_status = 'sold'
        WHERE exemplar_id = NEW.exemplar_id;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trigger_update_exemplar_after_sale
AFTER INSERT ON dhcp_store.sale_item
FOR EACH ROW
EXECUTE FUNCTION dhcp_store.update_exemplar_after_sale();