SELECT JSON_OBJECT(
    'calendarHeatmap', (
        SELECT JSON_ARRAYAGG(day_data)
        FROM (
            SELECT JSON_OBJECT(
                'date', DATE_FORMAT(post_date, '%Y-%m-%d'),
                'count', COUNT(*)
            ) AS day_data
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
            GROUP BY DATE(post_date)
        ) AS daily_posts
    ),
    'monthlyVolume', (
        SELECT JSON_ARRAYAGG(month_data)
        FROM (
            SELECT JSON_OBJECT(
                'month', DATE_FORMAT(post_date, '%Y-%m'),
                'monthName', DATE_FORMAT(post_date, '%b'),
                'count', COUNT(*),
                'words', SUM(LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1)
            ) AS month_data
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
            GROUP BY DATE_FORMAT(post_date, '%Y-%m')
            ORDER BY post_date
        ) AS monthly_posts
    ),
    'dayOfWeek', (
        SELECT JSON_ARRAYAGG(dow_data)
        FROM (
            SELECT JSON_OBJECT(
                'day', DAYNAME(post_date),
                'dayNum', DAYOFWEEK(post_date),
                'count', COUNT(*)
            ) AS dow_data
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
            GROUP BY DAYNAME(post_date), DAYOFWEEK(post_date)
            ORDER BY DAYOFWEEK(post_date)
        ) AS day_of_week_posts
    ),
    'timeOfDay', (
        SELECT JSON_ARRAYAGG(time_data)
        FROM (
            SELECT JSON_OBJECT(
                'period',
                    CASE
                        WHEN HOUR(post_date) >= 5 AND HOUR(post_date) < 12 THEN 'Morning'
                        WHEN HOUR(post_date) >= 12 AND HOUR(post_date) < 17 THEN 'Afternoon'
                        WHEN HOUR(post_date) >= 17 AND HOUR(post_date) < 21 THEN 'Evening'
                        ELSE 'Night'
                    END,
                'count', COUNT(*)
            ) AS time_data
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
            GROUP BY
                CASE
                    WHEN HOUR(post_date) >= 5 AND HOUR(post_date) < 12 THEN 'Morning'
                    WHEN HOUR(post_date) >= 12 AND HOUR(post_date) < 17 THEN 'Afternoon'
                    WHEN HOUR(post_date) >= 17 AND HOUR(post_date) < 21 THEN 'Evening'
                    ELSE 'Night'
                END
        ) AS time_of_day_posts
    )
) AS timeline_data;