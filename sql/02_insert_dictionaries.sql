
-- Step 2. Insert dictionaries

USE ad_analytics;

TRUNCATE TABLE channels;
TRUNCATE TABLE campaigns;

-- 1. Advertising channels

INSERT INTO channels
(channel_id, channel_name, channel_type)
VALUES
    (1, 'Google Ads', 'search'),
    (2, 'Yandex Ads', 'search'),
    (3, 'YouTube Ads', 'video'),
    (4, 'Email Marketing', 'email'),
    (5, 'TikTok Ads', 'social');

-- 2. Advertising campaigns
-- All campaigns are active around the current date.

INSERT INTO campaigns
SELECT
    1, 'Google Search - Brand',
    1, today() - 30, today() + 30,
    1500.00, 'Existing customers'

UNION ALL SELECT
    2, 'Google Search - New Users',
    1, today() - 30, today() + 30,
    2000.00, 'New customers'

UNION ALL SELECT
    3, 'Yandex Search - Retargeting',
    2, today() - 30, today() + 30,
    1200.00, 'Existing customers'

UNION ALL SELECT
    4, 'Yandex Display - Lookalike',
    2, today() - 30, today() + 30,
    1800.00, 'Potential customers'

UNION ALL SELECT
    5, 'YouTube - Awareness',
    3, today() - 30, today() + 30,
    2500.00, 'Broad audience'

UNION ALL SELECT
    6, 'YouTube - Product Review',
    3, today() - 30, today() + 30,
    1700.00, 'Interested customers'

UNION ALL SELECT
    7, 'Email - Weekly Newsletter',
    4, today() - 30, today() + 30,
    500.00, 'Existing customers'

UNION ALL SELECT
    8, 'Email - Special Offer',
    4, today() - 30, today() + 30,
    700.00, 'Returning customers'

UNION ALL SELECT
    9, 'TikTok - Brand Awareness',
    5, today() - 30, today() + 30,
    2200.00, 'Young audience'

UNION ALL SELECT
    10, 'TikTok - Conversion',
    5, today() - 30, today() + 30,
    1900.00, 'Potential customers';