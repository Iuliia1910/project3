-- Топ 5 каналов с лучшим CPA
USE ad_analytics;

SELECT
    k.channel_id,
    ch.channel_name,
    sum(k.conversions) AS total_conversions,
    round(sum(k.spend), 2) AS total_spend,
    round(
        toFloat64(sum(k.spend))
        / nullIf(toFloat64(sum(k.conversions)), 0),
        2
    ) AS cpa
FROM campaign_kpi AS k
INNER JOIN channels AS ch
    ON k.channel_id = ch.channel_id
GROUP BY k.channel_id, ch.channel_name
HAVING sum(k.conversions) > 0
ORDER BY cpa ASC
LIMIT 5;