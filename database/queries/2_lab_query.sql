SET search_path TO dhcp_store, public;

SELECT ex.exemplar_id AS "Идентификатор экземпляра",
    ex.serial_number AS "Серийный номер",
    cm.comp_name AS "название модели",
    ct.cat_name AS "Название категории",
    ex.exemp_status AS "Текущий статус экземпляра",
    'Отсутствует связь хотя бы с одной продажей' AS "Тип обнаруженной проблемы",
    NULL::VARCHAR(80) AS "Номер сборки",
    ex.arrival_date AS "Дата поступления экземпляра"
FROM exemplar ex
JOIN batch ba ON ba.batch_id = ex.batch_id
JOIN component_model cm ON cm.model_id = ba.model_id
JOIN category ct ON ct.category_id = cm.category_id
WHERE ex.exemp_status = 'sold' AND
    NOT EXISTS (
        SELECT 1
        FROM sale_item si
        WHERE si.exemplar_id = ex.exemplar_id
    )

UNION ALL
-- UNION убирает одинаковые строки, в этих запросах множества ответов
-- непересекающиеся => оптимальнее использовать UNION ALL

SELECT ex.exemplar_id AS "Идентификатор экземпляра",
    ex.serial_number AS "Серийный номер",
    cm.comp_name AS "название модели",
    ct.cat_name AS "Название категории",
    ex.exemp_status AS "Текущий статус экземпляра",
    'Установлен в сборку, но отсутствует резервирование' AS "Тип обнаруженной проблемы",
    bd.build_number AS "Номер сборки",
    ex.arrival_date AS "Дата поступления экземпляра"
FROM exemplar ex
JOIN batch ba ON ba.batch_id = ex.batch_id
JOIN component_model cm ON cm.model_id = ba.model_id
JOIN category ct ON ct.category_id = cm.category_id
JOIN build_item bi ON bi.exemplar_id = ex.exemplar_id
JOIN build bd ON bd.build_id = bi.build_id
WHERE NOT EXISTS (
    SELECT 1
    FROM exemplar_reservation er
    JOIN customer_order co ON co.order_id = er.order_id
    WHERE er.exemplar_id = ex.exemplar_id AND
        er.exemp_status IN ('active', 'fulfilled') AND
        co.configuration_id = bd.configuration_id
)

ORDER BY "Тип обнаруженной проблемы", "Дата поступления экземпляра", "Идентификатор экземпляра";