SET search_path TO dhcp_store, public;

BEGIN;

DELETE FROM dhcp_store.build_item WHERE build_id IN (901, 902);
DELETE FROM dhcp_store.build      WHERE build_id IN (901, 902);
DELETE FROM dhcp_store.exemplar   WHERE exemplar_id = 10376;
UPDATE dhcp_store.build_configuration SET build_status = 'approved' WHERE configuration_id = 1;

INSERT INTO dhcp_store.build (build_id, configuration_id, build_number, build_status)
OVERRIDING SYSTEM VALUE VALUES
    (901, 1, 'BLD-TEST-A', 'in_progress'),
    (902, 1, 'BLD-TEST-B', 'in_progress')
ON CONFLICT (build_id) DO NOTHING;

INSERT INTO dhcp_store.exemplar (exemplar_id, batch_id, serial_number, arrival_date, exemp_status)
OVERRIDING SYSTEM VALUE VALUES
    (10376, 523, 'SN-103-R02', CURRENT_DATE - 5, 'reserved')
ON CONFLICT (exemplar_id) DO NOTHING;

DO $$
BEGIN
    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (901, 10351);
        RAISE NOTICE 'OK (успех in_stock): вставка прошла';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'FAIL (успех in_stock): %', SQLERRM;
    END;
END $$;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT * FROM (VALUES
            ('defective',                 901,    10399, 'Экземпляр не доступен'),
            ('уже в другой сборке',       902,    10351, 'Экземпляр участвует уже в другой сборке'),
            ('модель не в конфигурации',  902,    10651, 'Модель экземпляра не входит в конфигурацию'),
            ('reserved без резерва',      901,    10376, 'Экземпляр не доступен'),
            ('нет сборки',                999999, 10151, 'Сборка, экземпляр или конфигурация не найдена'),
            ('нет экземпляра',            902,    999999,'Сборка, экземпляр или конфигурация не найдена')
        ) AS c (case_name, build_id, exemplar_id, expected)
    LOOP
        BEGIN
            EXECUTE format(
                'INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (%s, %s)',
                r.build_id, r.exemplar_id);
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

DO $$
BEGIN
    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (901, 10374);
        RAISE NOTICE 'OK (reserved с резервом): вставка прошла';
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'FAIL (reserved с резервом): %', SQLERRM;
    END;
END $$;

UPDATE dhcp_store.build_configuration SET build_status = 'draft' WHERE configuration_id = 1;

DO $$
BEGIN
    BEGIN
        INSERT INTO dhcp_store.build_item (build_id, exemplar_id) VALUES (902, 10152);
        RAISE NOTICE 'FAIL (конфигурация не согласована): ошибки не было';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM LIKE '%Конфигурация не согласована%' THEN
            RAISE NOTICE 'OK (конфигурация не согласована): %', SQLERRM;
        ELSE
            RAISE NOTICE 'FAIL (конфигурация не согласована): %', SQLERRM;
        END IF;
    END;
END $$;

UPDATE dhcp_store.build_configuration SET build_status = 'approved' WHERE configuration_id = 1;

SELECT build_id, exemplar_id FROM dhcp_store.build_item
WHERE build_id IN (901, 902)
ORDER BY build_id, exemplar_id;

DELETE FROM dhcp_store.build_item WHERE build_id IN (901, 902);
DELETE FROM dhcp_store.build      WHERE build_id IN (901, 902);
DELETE FROM dhcp_store.exemplar   WHERE exemplar_id = 10376;
UPDATE dhcp_store.build_configuration SET build_status = 'approved' WHERE configuration_id = 1;

DO $$
BEGIN
    IF (SELECT count(*) FROM dhcp_store.build_item WHERE build_id IN (901, 902)) = 0
       AND (SELECT count(*) FROM dhcp_store.build WHERE build_id IN (901, 902)) = 0
       AND (SELECT count(*) FROM dhcp_store.exemplar WHERE exemplar_id = 10376) = 0
       AND (SELECT build_status FROM dhcp_store.build_configuration WHERE configuration_id = 1) = 'approved'
    THEN
        RAISE NOTICE 'CLEANUP OK';
    ELSE
        RAISE NOTICE 'CLEANUP FAIL: остались тестовые данные';
    END IF;
END $$;

COMMIT;