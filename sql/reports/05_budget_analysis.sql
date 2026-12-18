-- Соотношение фактических затрат с дневным бюджетом
USE ad_analytics;

SELECT
    k.campaign_id,
    c.campaign_name,
    k.event_date,
    round(sum(k.spend), 2) AS actual_spend,
    c.daily_budget,
    round(
        toFloat64(sum(k.spend)) - toFloat64(c.daily_budget),
        2
    ) AS budget_difference,
    round(
        toFloat64(sum(k.spend))
        / nullIf(toFloat64(c.daily_budget), 0) * 100,
        2
    ) AS budget_utilization_pct,
    if(
        sum(k.spend) > c.daily_budget,
        'Over budget',
        'Within budget'
    ) AS budget_status
FROM campaign_kpi AS k
INNER JOIN campaigns AS c
    ON k.campaign_id = c.campaign_id
GROUP BY
    k.campaign_id,
    c.campaign_name,
    k.event_date,
    c.daily_budget
ORDER BY k.event_date DESC, k.campaign_id
LIMIT 50;