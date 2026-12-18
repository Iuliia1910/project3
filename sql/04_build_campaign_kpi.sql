
-- Шаг 4. ETL: формирование витрины KPI рекламных кампаний

USE ad_analytics;

-- Очищаем витрину перед повторной загрузкой
TRUNCATE TABLE campaign_kpi;

-- Агрегируем события и рассчитываем KPI
INSERT INTO campaign_kpi
(
    campaign_id,
    event_date,
    channel_id,
    impressions,
    clicks,
    conversions,
    spend,
    revenue,
    ctr,
    cvr,
    cpa,
    roi
)
SELECT
    campaign_id,
    event_date,
    channel_id,
    impressions,
    clicks,
    conversions,
    spend,
    revenue,

    -- CTR = клики / показы
    if(
        impressions = 0,
        0.0,
        toFloat64(clicks) / toFloat64(impressions)
    ) AS ctr,

    -- CVR = конверсии / клики
    if(
        clicks = 0,
        0.0,
        toFloat64(conversions) / toFloat64(clicks)
    ) AS cvr,

    -- CPA = расходы / конверсии
    if(
        conversions = 0,
        CAST(NULL, 'Nullable(Decimal(18, 2))'),
        CAST(
            round(toFloat64(spend) / toFloat64(conversions), 2),
            'Nullable(Decimal(18, 2))'
        )
    ) AS cpa,

    -- ROI = (дохоод - расход) / расход
    if(
        spend = 0,
        CAST(NULL, 'Nullable(Float64)'),
        (toFloat64(revenue) - toFloat64(spend))
            / toFloat64(spend)
    ) AS roi

FROM
(
    SELECT
        campaign_id,
        event_date,
        channel_id,

        countIf(event_type = 'impression') AS impressions,
        countIf(event_type = 'click') AS clicks,
        countIf(event_type = 'conversion') AS conversions,

        sum(cost) AS spend,
        sum(revenue) AS revenue

    FROM raw_ads_events

    GROUP BY
        campaign_id,
        event_date,
        channel_id
);
