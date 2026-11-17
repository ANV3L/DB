SET search_path TO dhcp_store, public;

WITH months AS (
    SELECT generate_series(
        date_trunc('MONTH', CURRENT_DATE - INTERVAL '11 MONTHS'),
        date_trunc('MONTH', CURRENT_DATE),
        INTERVAL '1 MONTH'
    )::date AS sale_month
), months_model AS (
    SELECT cm.model_id, cm.comp_name,
        cm.manufacturer, ct.cat_name,
        mnths.sale_month
    FROM component_model cm
    JOIN category ct ON ct.category_id = cm.category_id
    CROSS JOIN months mnths
), months_exemplars AS (
    SELECT DISTINCT cm.model_id, 
        date_trunc('MONTH', sl.sale_date)::date AS sale_month,
        si.exemplar_id,
        cm.price
    FROM sale sl
    JOIN sale_item si ON si.sale_id = sl.sale_id
    JOIN exemplar ex ON ex.exemplar_id = si.exemplar_id
    JOIN batch ba ON ba.batch_id = ex.batch_id
    JOIN component_model cm ON cm.model_id = ba.model_id
    WHERE sl.sale_status = 'completed' AND
        sl.sale_date >= date_trunc('MONTH', CURRENT_DATE - INTERVAL '11 MONTHS')
), months_sale AS (
    SELECT me.model_id, me.sale_month,
        COUNT(1) AS solded_exemplars,
        SUM(me.price) AS summ
    FROM months_exemplars me
    GROUP BY me.model_id, me.sale_month
), grid AS (
    SELECT mm.model_id, mm.comp_name,
        mm.manufacturer, mm.cat_name,
        mm.sale_month,
        COALESCE(ms.solded_exemplars, 0) AS solded_exemplars,
        COALESCE(ms.summ, 0) AS summ
    FROM months_model mm
    LEFT JOIN months_sale ms ON ms.model_id = mm.model_id
        AND ms.sale_month = mm.sale_month
)

SELECT gr.model_id AS "Идентификатор модели",
    gr.comp_name AS "Название модели",
    gr.manufacturer AS "Производитель",
    gr.cat_name AS "Категория",
    gr.sale_month AS "Месяц",
    gr.solded_exemplars AS "Кол-во экземпляров за месяц",
    gr.summ AS "Стоимость экземпляров за месяц",
    SUM(gr.solded_exemplars) OVER w AS "Кол-во экземпляров за 3 месяца",
    ROUND(AVG(gr.solded_exemplars) OVER w, 2) AS "Ср кол-во экземпляров за 3 месяца",
    MAX(gr.solded_exemplars) OVER w AS "Макс число продаж за 3 месяца"

FROM grid gr
WINDOW w AS (
    PARTITION BY gr.model_id
    ORDER BY gr.sale_month
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
)
ORDER BY gr.cat_name, gr.comp_name, gr.model_id, gr.sale_month;