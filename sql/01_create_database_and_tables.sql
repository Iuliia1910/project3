-- Шаг 1. Создание базы данных и таблиц

CREATE DATABASE IF NOT EXISTS ad_analytics;

USE ad_analytics;

-- 1. Рекламные каналы

CREATE TABLE IF NOT EXISTS channels
(
    channel_id UInt16,
    channel_name String,
    channel_type LowCardinality(String)
)
ENGINE = MergeTree
ORDER BY channel_id;


-- 2. Рекламные кампании

CREATE TABLE IF NOT EXISTS campaigns
(
    campaign_id UInt32,
    campaign_name String,
    channel_id UInt16,
    start_date Date,
    end_date Date,
    daily_budget Decimal(12, 2),
    target_audience LowCardinality(String)
)
ENGINE = MergeTree
ORDER BY campaign_id;


-- 3. Таблица исходных рекламных событий

CREATE TABLE IF NOT EXISTS raw_ads_events
(
    event_id UUID,
    event_date Date,
    event_time DateTime64(3),

    campaign_id UInt32,
    channel_id UInt16,

    event_type Enum8(
        'impression' = 1,
        'click' = 2,
        'conversion' = 3
    ),

    cost Decimal(12, 2),
    revenue Decimal(12, 2),

    device LowCardinality(String),
    country LowCardinality(String),

    user_id UUID,
    session_id UUID,

    impression_id Nullable(UUID),
    click_id Nullable(UUID)
)
ENGINE = MergeTree
PARTITION BY toYYYYMM(event_date)
ORDER BY
(
    campaign_id,
    event_date,
    channel_id,
    event_type,
    event_time,
    event_id
)
TTL event_date + INTERVAL 2 YEAR DELETE;

-- 4. Витрина KPI рекламных кампаний

CREATE TABLE IF NOT EXISTS campaign_kpi
(
    campaign_id UInt32,
    event_date Date,
    channel_id UInt16,

    impressions UInt64,
    clicks UInt64,
    conversions UInt64,

    spend Decimal(18, 2),
    revenue Decimal(18, 2),

    ctr Float64,
    cvr Float64,
    cpa Nullable(Decimal(18, 2)),
    roi Nullable(Float64)
)
ENGINE = MergeTree
PARTITION BY toYYYYMM(event_date)
ORDER BY
(
    campaign_id,
    event_date,
    channel_id
);
