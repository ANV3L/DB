CREATE OR REPLACE PROCEDURE dhcp_store.complete_build(pBuildId INT)
LANGUAGE plpgsql
AS $$
DECLARE
    pConfigurationId INT;
    pBuildStatus VARCHAR(20);
    pTestId INT;
    pStatus VARCHAR(20);
BEGIN
    SELECT b.configuration_id, b.build_status
    INTO pConfigurationId, pBuildStatus
    FROM dhcp_store.build b
    WHERE b.build_id = pBuildId
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Сборка не найдена';
    END IF;

    IF pBuildStatus = 'completed' THEN
        RAISE EXCEPTION 'Сборка уже завершена';
    END IF;

    SELECT bt.test_id, bt.test_status
    INTO pTestId, pStatus
    FROM dhcp_store.build_test bt
    WHERE bt.build_id = pBuildId
    ORDER BY bt.test_date DESC LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Тестов нет';
    END IF;

    IF pStatus <> 'passed' THEN
        RAISE EXCEPTION 'Тесты не пройдены';
    END IF;

    UPDATE dhcp_store.exemplar_reservation er
    SET exemp_status = 'fulfilled'
    WHERE er.exemp_status = 'active' AND 
        er.exemplar_id IN (
            SELECT bi.exemplar_id FROM dhcp_store.build_item bi
            WHERE bi.build_id = pBuildId
        );

    UPDATE dhcp_store.exemplar
    SET exemp_status = 'used'
    WHERE exemplar_id IN (
        SELECT bi.exemplar_id FROM dhcp_store.build_item bi
        WHERE bi.build_id = pBuildId
    );

    UPDATE dhcp_store.build
    SET build_status = 'completed'
    WHERE build_id = pBuildId;

    UPDATE dhcp_store.build_configuration
    SET build_status = 'assembled'
    WHERE configuration_id = pConfigurationId;
END;
$$;