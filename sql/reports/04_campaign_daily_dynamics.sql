--  Расходы и доходы по дням для выбранной кампании
USE ad_analytics;

SELECT
    event_date,
    campaign_id,
    sum(spend) AS daily_spend,
    sum(revenue) AS daily_revenue,
    sum(revenue) - sum(spend) AS daily_profit
FROM campaign_kpi
WHERE campaign_id = 1
GROUP BY event_date, campaign_id
ORDER BY event_date;