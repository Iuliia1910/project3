-- Проверки оптимизации и администрирования
USE ad_analytics;

-- 1. Движки таблиц, партиционирование, ключи сортировки и размер данных
SELECT
    name AS table_name,
    engine,
    partition_key,
    sorting_key,
    total_rows,
    formatReadableSize(total_bytes) AS data_size
FROM system.tables
WHERE database = 'ad_analytics'
ORDER BY name;

-- 2. Размер данных и количество активных партиций
SELECT
    table,
    count() AS active_parts,
    uniqExact(partition) AS partitions_count,
    sum(rows) AS total_rows,
    formatReadableSize(sum(bytes_on_disk)) AS data_size
FROM system.parts
WHERE database = 'ad_analytics'
  AND active = 1
GROUP BY table
ORDER BY table;

-- 3. Текущие фоновые слияния
SELECT
    database,
    table,
    elapsed,
    progress,
    num_parts
FROM system.merges
WHERE database = 'ad_analytics';

-- 4. Сброс журналов перед проверкой истории запросов
SYSTEM FLUSH LOGS;

-- 5. Последние завершённые запросы, связанные с витриной KPI
SELECT
    event_time,
    type,
    query_duration_ms,
    read_rows,
    result_rows,
    query
FROM system.query_log
WHERE event_date >= today() - INTERVAL 1 DAY
  AND type = 'QueryFinish'
  AND query LIKE '%campaign_kpi%'
ORDER BY event_time DESC
LIMIT 10;