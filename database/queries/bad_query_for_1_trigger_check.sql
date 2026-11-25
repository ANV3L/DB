SET search_path TO dhcp_store, public;

BEGIN;

INSERT INTO dhcp_store.build (build_id, configuration_id, build_number, build_status)
OVERRIDING SYSTEM VALUE VALUES
    (901, 1, 'BLD-TEST-A', 'in_progress'),
    (902, 1, 'BLD-TEST-B', 'in_progress');

-- 1. Успех
INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (901, 10351);

-- 2–4. Негативные случаи: каждый должен дать свою ошибку
DO $$
BEGIN
    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (901, 10399);
        RAISE NOTICE 'FAIL (defective): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (defective): %', SQLERRM;
    END;

    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (902, 10351);
        RAISE NOTICE 'FAIL (other build): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (other build): %', SQLERRM;
    END;

    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (902, 10651);
        RAISE NOTICE 'FAIL (wrong model): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'OK (wrong model): %', SQLERRM;
    END;
END $$;

SELECT * FROM dhcp_store.build_item WHERE build_id IN (901, 902);

ROLLBACK;