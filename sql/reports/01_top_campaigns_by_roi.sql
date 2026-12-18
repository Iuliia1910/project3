-- Топ 5 кампаний по ROI за последние 7 дней
USE ad_analytics;

SELECT
    k.campaign_id,
    c.campaign_name,
    sum(k.spend) AS total_spend,
    sum(k.revenue) AS total_revenue,
    round(
        (toFloat64(sum(k.revenue)) - toFloat64(sum(k.spend)))
        / nullIf(toFloat64(sum(k.spend)), 0),
        4
    ) AS roi
FROM campaign_kpi AS k
INNER JOIN campaigns AS c
    ON k.campaign_id = c.campaign_id
WHERE k.event_date >= today() - INTERVAL 6 DAY
  AND k.event_date <= today()
GROUP BY k.campaign_id, c.campaign_name
HAVING sum(k.spend) > 0
ORDER BY roi DESC
LIMIT 5;