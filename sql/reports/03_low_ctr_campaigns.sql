-- Кампании с CTR ниже 1%
USE ad_analytics;

SELECT
    k.campaign_id,
    c.campaign_name,
    sum(k.impressions) AS total_impressions,
    sum(k.clicks) AS total_clicks,
    round(
        toFloat64(sum(k.clicks))
        / nullIf(toFloat64(sum(k.impressions)), 0),
        4
    ) AS ctr
FROM campaign_kpi AS k
INNER JOIN campaigns AS c
    ON k.campaign_id = c.campaign_id
GROUP BY k.campaign_id, c.campaign_name
HAVING sum(k.impressions) > 0
   AND toFloat64(sum(k.clicks)) / sum(k.impressions) < 0.01
ORDER BY ctr ASC;