SET search_path TO dhcp_store, public;

WITH sold AS (
    SELECT si.exemplar_id, s.sale_id,
        cm.model_id, cm.price,
        ct.category_id, ct.cat_name,
        cm.manufacturer
    FROM sale s
    JOIN sale_item si ON si.sale_id = s.sale_id
    JOIN exemplar ex ON ex.exemplar_id = si.exemplar_id
    JOIN batch ba ON ba.batch_id = ex.batch_id
    JOIN component_model cm ON cm.model_id = ba.model_id
    JOIN category ct ON ct.category_id = cm.category_id
    WHERE s.sale_status = 'completed' AND
        s.sale_date >= CURRENT_DATE - INTERVAL '12 MONTHS'
), warr_claims AS (
    SELECT wc.exemplar_id, 
        COUNT(wc.exemplar_id) AS claims
    FROM warranty_claim wc
    WHERE wc.exemplar_id IN (SELECT exemplar_id FROM sold)
    GROUP BY wc.exemplar_id
)


SELECT sd.cat_name AS "Название категории",
    sd.manufacturer AS "Производитель",
    COUNT(sd.sale_id) AS "Количество проданных экземпляров",
    COUNT(DISTINCT sd.sale_id) AS "Количество различных продаж",
    COUNT(DISTINCT sd.model_id) AS "Количество различных моделей",
    SUM(sd.price) AS "Суммарная расчетная стоимость", -- Не использую COALESCE(), тк атрибут NOT NULl
    COALESCE(SUM(wc.claims), 0) AS "Количество гарантийных обращений",
    COUNT(wc.exemplar_id) AS "Количество различных экземпляров",
    ROUND(COUNT(wc.exemplar_id) * 100.0 / COUNT(1), 2) AS "Доля таких экземпляров"
FROM sold sd
LEFT JOIN warr_claims wc ON wc.exemplar_id = sd.exemplar_id
GROUP BY sd.category_id, sd.manufacturer, sd.cat_name
HAVING COUNT(sd.exemplar_id) >= 5 AND
    COUNT(DISTINCT sd.sale_id) >= 3
ORDER BY "Доля таких экземпляров" DESC, "Количество проданных экземпляров" DESC;