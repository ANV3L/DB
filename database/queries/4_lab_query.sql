SET search_path TO dhcp_store, public;

WITH delivered AS (
    SELECT b.batch_id, b.model_id, 
    b.arrival_date, b.purchase_price,
    sp.supplier_id
    FROM batch b
    JOIN supply sp ON sp.supply_id = b.supply_id
    WHERE sp.sup_status = 'delivered' -- Учитывать только
    -- партии из поставок со статусом 'delivered'
), prices_story AS (
    SELECT d.*,
        -- для каждой партии определить:
        LAG(d.purchase_price) OVER w AS prev_price, -- закупочную 
        LAG(d.arrival_date) OVER w AS prev_arrival_date,
        LAG(d.supplier_id) OVER w AS prev_supplier_id
    FROM delivered d
    WINDOW w AS (
        PARTITION BY d.model_id
        ORDER BY d.arrival_date, d.batch_id -- последовательность
        -- партий одной модели определять по дате поступления, 
        -- и batch_id
    )
), changess AS (
    SELECT ps.*,
        (ps.purchase_price - ps.prev_price) AS abs_change,
        ROUND((ps.purchase_price - ps.prev_price) * 100.0 / NULLIF(ps.prev_price, 0), 2) AS prcnt_price_change
        FROM prices_story ps
        WHERE ps.prev_price IS NOT NULL -- Первую партию каждой модели не выводить
)

SELECT 
    ch.model_id AS "Идентификатор модели",
    cm.comp_name AS "Название модели",
    cm.manufacturer AS "Производитель",
    cat.cat_name AS "категория",
    ch.batch_id AS "Идентификатор партии",
    ch.arrival_date AS "Дата поступления",
    ch.prev_price AS "Предыдущую закупочную цену",
    ch.purchase_price AS "Текущая закупочная цена",
    ch.abs_change AS "абсолютное изменение цены",
    ch.prcnt_price_change AS "процентное изменение цены", -- относительно предыдущей партии
    ls.sup_name AS "Предыдущий поставщик",
    rs.sup_name AS "Текущий поставщик",
    (ch.arrival_date - ch.prev_arrival_date) AS "кол-во дней между поставками",
    CASE 
        WHEN ch.purchase_price > ch.prev_price THEN 'PRICE_INCREASE'
        WHEN ch.purchase_price < ch.prev_price THEN 'PRICE_DECREASE'
        ELSE 'NO_CHANGE'
    END AS "направление изменения цены"
FROM changess ch 
JOIN component_model cm ON cm.model_id = ch.model_id
JOIN category cat ON cat.category_id = cm.category_id
JOIN supplier ls ON ls.supplier_id = ch.prev_supplier_id
JOIN supplier rs ON rs.supplier_id = ch.supplier_id
WHERE ABS(ch.prcnt_price_change) >= 10
------------ Процентное изменение цены
ORDER BY ABS(ch.prcnt_price_change) DESC,
    "Идентификатор модели", "Дата поступления";