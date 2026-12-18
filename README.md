# Итоговый проект
## Описание проекта

Проект представляет собой аналитическую базу данных для оценки эффективности рекламных кампаний.

В рамках проекта реализованы:

- хранение исходных рекламных событий;
- справочники рекламных каналов и кампаний;
- ETL-процесс формирования агрегированной витрины KPI;
- SQL-отчёты для анализа эффективности кампаний;
- проверки хранения, партиционирования и состояния запросов.


## Структура проекта

```text
project3/
├── docs/
│   └── architecture_report.md
├── sql/
│   ├── 01_create_database_and_tables.sql
│   ├── 02_insert_dictionaries.sql
│   ├── 03_generate_events.sql
│   ├── 04_build_campaign_kpi.sql
│   ├── 05_optimization_checks.sql
│   └── reports/
│       ├── 01_top_campaigns_by_roi.sql
│       ├── 02_top_channels_by_cpa.sql
│       ├── 03_low_ctr_campaigns.sql
│       ├── 04_campaign_daily_dynamics.sql
│       └── 05_budget_analysis.sql
└── README.md
```

## Порядок запуска

Все команды выполняются из корневой папки проекта.

### 1. Создание базы данных и таблиц

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/01_create_database_and_tables.sql
```

### 2. Заполнение справочников

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/02_insert_dictionaries.sql
```

### 3. Генерация рекламных событий

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/03_generate_events.sql
```

### 4. Формирование витрины KPI

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/04_build_campaign_kpi.sql
```

### 5. Выполнение проверок оптимизации

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/05_optimization_checks.sql
```

### 6. Выполнение аналитических отчётов

Каждый отчёт запускается отдельно:

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/reports/01_top_campaigns_by_roi.sql

docker exec -i clickhouse-server clickhouse-client --multiquery < sql/reports/02_top_channels_by_cpa.sql

docker exec -i clickhouse-server clickhouse-client --multiquery < sql/reports/03_low_ctr_campaigns.sql

docker exec -i clickhouse-server clickhouse-client --multiquery < sql/reports/04_campaign_daily_dynamics.sql

docker exec -i clickhouse-server clickhouse-client --multiquery < sql/reports/05_budget_analysis.sql
```

## Структура базы данных

| Таблица | Назначение |
|---|---|
| `channels` | Справочник рекламных каналов |
| `campaigns` | Справочник рекламных кампаний |
| `raw_ads_events` | Исходные рекламные события |
| `campaign_kpi` | Агрегированная витрина показателей |

## Основные показатели

В витрине `campaign_kpi` рассчитываются:

- **Impressions** — количество показов.
- **Clicks** — количество кликов.
- **Conversions** — количество конверсий.
- **Spend** — рекламные расходы.
- **Revenue** — доход.
- **CTR** — отношение кликов к показам.
- **CVR** — отношение конверсий к кликам.
- **CPA** — расходы на одну конверсию.
- **ROI** — рентабельность рекламных расходов.

## Аналитические отчёты

1. Топ-5 рекламных кампаний по ROI за последние 7 дней.
2. Топ-5 рекламных каналов по CPA.
3. Кампании с CTR ниже 1%.
4. Динамика расходов, доходов и прибыли по дням для выбранной кампании.
5. Сравнение фактических расходов с дневным бюджетом кампаний.

## Результаты

В тестовом наборе данных сформировано:

- 5 рекламных каналов;
- 10 рекламных кампаний;
- 15 000 рекламных событий;
- 300 строк в итоговой витрине KPI;
- 3 типа событий;
- 3 устройства и 6 стран.

Корректность агрегации проверена сравнением исходных событий с итоговой витриной. Также проверены формулы KPI, партиционирование, размеры таблиц, TTL и системные журналы ClickHouse.

Дополнительные архитектурные решения описаны в файле `docs/architecture_report.md`.