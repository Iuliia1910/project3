
-- Шаг 3. Генерация исходных рекламных событий

USE ad_analytics;

-- Очищаем таблицу перед повторной генерацией
TRUNCATE TABLE raw_ads_events;

-- Удаляем временную таблицу, если она осталась в текущей сессии
DROP TEMPORARY TABLE IF EXISTS generated_base;

-- Создаём 12 000 базовых показов
-- UUID генерируются один раз и сохраняются во временной таблице
CREATE TEMPORARY TABLE generated_base
ENGINE = Memory
AS
SELECT
    number,
    reinterpretAsUUID(MD5(concat(toString(number), ':impression'))) AS impression_uuid,
    reinterpretAsUUID(MD5(concat(toString(number), ':click'))) AS click_uuid,
    reinterpretAsUUID(MD5(concat(toString(number), ':user'))) AS user_uuid,
    reinterpretAsUUID(MD5(concat(toString(number), ':session'))) AS session_uuid,

    today() - toIntervalDay(number % 30) AS event_date,

    toDateTime64(
        toDateTime(today() - toIntervalDay(number % 30))
        + toIntervalSecond(number % 86400),
        3
    ) AS event_time,

    toUInt32(intDiv(number, 30) % 10 + 1) AS campaign_id,
    toUInt16(intDiv(number, 30) % 10 + 1) AS channel_id,

    arrayElement(
        ['Desktop', 'Mobile', 'Tablet'],
        toUInt64(number % 3) + 1
    ) AS device,

    arrayElement(
        ['Russia', 'Kazakhstan', 'Belarus',
         'Armenia', 'Uzbekistan', 'Georgia'],
        toUInt64(number % 6) + 1
    ) AS country

FROM numbers(12000) AS n
INNER JOIN campaigns AS c
    ON c.campaign_id = toUInt32(intDiv(number, 30) % 10 + 1);


-- 1. Загружаем показы: 12 000 событий
INSERT INTO raw_ads_events
(
    event_id,
    event_date,
    event_time,
    campaign_id,
    channel_id,
    event_type,
    cost,
    revenue,
    device,
    country,
    user_id,
    session_id,
    impression_id,
    click_id
)
SELECT
    impression_uuid,
    event_date,
    event_time,
    campaign_id,
    channel_id,
    'impression',
    toDecimal64(2 + toInt64(number % 7), 2) / 100,
    0,
    device,
    country,
    user_uuid,
    session_uuid,
    impression_uuid,
    CAST(NULL, 'Nullable(UUID)')
FROM generated_base;


-- 2. Загружаем клики: 2 400 событий
-- Каждый пятый показ получает клик
INSERT INTO raw_ads_events
(
    event_id,
    event_date,
    event_time,
    campaign_id,
    channel_id,
    event_type,
    cost,
    revenue,
    device,
    country,
    user_id,
    session_id,
    impression_id,
    click_id
)
SELECT
    click_uuid,
    event_date,
    event_time + INTERVAL 1 SECOND,
    campaign_id,
    channel_id,
    'click',
    toDecimal64(30 + toInt64(number % 121), 2) / 100,
    0,
    device,
    country,
    user_uuid,
    session_uuid,
    impression_uuid,
    click_uuid
FROM generated_base
WHERE intDiv(number, 300) % 5 = 0;


-- 3. Загружаем конверсии: 600 событий
-- Каждая двадцатая базовая запись получает конверсию
-- Следовательно, каждая конверсия связана с кликом и показом
INSERT INTO raw_ads_events
(
    event_id,
    event_date,
    event_time,
    campaign_id,
    channel_id,
    event_type,
    cost,
    revenue,
    device,
    country,
    user_id,
    session_id,
    impression_id,
    click_id
)
SELECT
    generateUUIDv4(),
    event_date,
    event_time + INTERVAL 2 SECOND,
    campaign_id,
    channel_id,
    'conversion',
    0,
    toDecimal64(2000 + toInt64(number % 18001), 2) / 100,
    device,
    country,
    user_uuid,
    session_uuid,
    impression_uuid,
    click_uuid
FROM generated_base
WHERE intDiv(number, 300) % 20 = 0;
