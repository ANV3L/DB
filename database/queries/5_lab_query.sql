SET search_path TO dhcp_store, public;

WITH sold_items AS ( -- Отбираем завершенные продажи за последний год
    SELECT DISTINCT cm.model_id, cm.category_id, si.exemplar_id, s.sale_id
    FROM sale s
    JOIN sale_item si ON si.sale_id = s.sale_id
    JOIN exemplar ex ON ex.exemplar_id = si.exemplar_id
    JOIN batch ba ON ba.batch_id = ex.batch_id
    JOIN component_model cm ON cm.model_id = ba.model_id
    WHERE s.sale_status = 'completed' AND 
        s.sale_date >= CURRENT_DATE - INTERVAL '12 months'
), model_sales AS ( -- считаем для каждой модели количество проданных экземпляров + кол-во продаж
    SELECT model_id, category_id,
        COUNT(DISTINCT exemplar_id) AS sold_qty,
        COUNT(DISTINCT sale_id) AS sales_cnt
    FROM sold_items
    GROUP BY model_id, category_id
), sold_ex AS (
    SELECT DISTINCT model_id, exemplar_id FROM sold_items
), model_claims AS ( -- Считаем кол-во гарантийных обращений и кол-во экземпляров, по которым открывались warrs
    SELECT se.model_id,
        COUNT(wc.claim_id) AS claims_cnt,
        COUNT(DISTINCT wc.exemplar_id) AS warr_exemplars
    FROM sold_ex se
    JOIN warranty_claim wc ON wc.exemplar_id = se.exemplar_id
    WHERE wc.claim_date >= CURRENT_DATE - INTERVAL '12 months'
    GROUP BY se.model_id
), stock AS ( -- смотрим остаток
    SELECT ba.model_id, COUNT(*) AS in_stock_cnt
    FROM exemplar ex
    JOIN batch ba ON ba.batch_id = ex.batch_id
    WHERE ex.exemp_status = 'in_stock'
    GROUP BY ba.model_id
), model_stats AS ( -- Собираем в статистику
    SELECT ms.category_id, ms.model_id, ms.sold_qty, ms.sales_cnt,
        COALESCE(st.in_stock_cnt, 0) AS in_stock_cnt,
        COALESCE(mc.claims_cnt, 0) AS claims_cnt,
        COALESCE(mc.warr_exemplars, 0) AS warr_exemplars,
        ROUND(COALESCE(mc.warr_exemplars, 0) * 100.0 / ms.sold_qty, 2) AS warr_pct
    FROM model_sales ms
    LEFT JOIN model_claims mc ON mc.model_id = ms.model_id
    LEFT JOIN stock st ON st.model_id = ms.model_id
),
ranked AS ( -- делаем из статистики рейтинг
    SELECT ms.*,
        RANK() OVER (PARTITION BY category_id ORDER BY sold_qty DESC) AS cat_sales_rank,
        RANK() OVER (PARTITION BY category_id ORDER BY warr_exemplars DESC) AS cat_warr_rank,
        RANK() OVER (ORDER BY sales_cnt DESC) AS overall_sales_rank,
        NTILE(4) OVER (PARTITION BY category_id ORDER BY sold_qty DESC) AS quartile_grp
    FROM model_stats ms
)
SELECT
    ct.cat_name AS "Название категории",
    cm.comp_name AS "Название модели",
    cm.manufacturer AS "Название производителя",
    r.sold_qty AS "Кол-во проданных экземпляров",
    r.sales_cnt AS "Кол-во продаж",
    r.in_stock_cnt AS "Текущий остаток",
    r.claims_cnt AS "Кол-во гарантийных обращений",
    r.warr_exemplars AS "Кол-во гарантийных экземпляров",
    r.warr_pct AS "Процент гарантийных экземпляров",
    r.cat_sales_rank AS "Место по продажам внутри категории",
    r.cat_warr_rank AS "Место по гарант экземпл внутри категории",
    r.overall_sales_rank AS "Общее место по продажам",
    r.quartile_grp AS "Номер квартильной группы"
FROM ranked r
JOIN component_model cm ON cm.model_id = r.model_id
JOIN category ct ON ct.category_id = r.category_id
ORDER BY "Название категории", 
    "Место по продажам внутри категории", 
    "Название модели";