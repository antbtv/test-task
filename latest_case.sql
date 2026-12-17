-- Убираем повторы входного списка до поиска дел.
WITH requested AS (
    SELECT DISTINCT inn FROM spis_inn
),
entities AS (
    SELECT r.inn, e.id_entity
    FROM requested r
    JOIN wt_ul u ON u.inn = r.inn
    JOIN wt_entity_egrn e ON e.id = u.entity_egrn_id
    UNION ALL
    SELECT r.inn, i.id_entity
    FROM requested r
    JOIN wt_io i ON i.inn = r.inn
    UNION ALL
    SELECT r.inn, f.id_entity
    FROM requested r
    JOIN wt_fl f ON f.inn = r.inn
),
latest AS (
    -- После фильтрации берём максимальный ID по всем записям одного ИНН.
    SELECT DISTINCT ON (e.inn) e.inn, d.tax_unit_code, d.state, d.id
    FROM entities e
    JOIN taxpayer t ON t.egrn_tp_id = e.id_entity
    JOIN debtor_file d ON d.taxpayer_id = t.id
    WHERE d.drop_date IS NULL
    ORDER BY e.inn, d.id DESC
)
SELECT l.inn, l.tax_unit_code, l.state, l.id, s.name
FROM latest l
LEFT JOIN v_file_state s ON s.id = l.state
ORDER BY l.inn;
