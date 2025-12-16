SELECT JSON_OBJECT(
    'lengthDistribution', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'category',
                    CASE
                        WHEN word_count < 300 THEN 'Short (<300)'
                        WHEN word_count >= 300 AND word_count < 600 THEN 'Medium (300-600)'
                        WHEN word_count >= 600 AND word_count < 1000 THEN 'Long (600-1000)'
                        WHEN word_count >= 1000 AND word_count < 2000 THEN 'Very Long (1000-2000)'
                        ELSE 'Epic (2000+)'
                    END,
                'count', COUNT(*),
                'avgWords', ROUND(AVG(word_count), 0)
            )
        )
        FROM (
            SELECT
                ID,
                (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1) AS word_count
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
        ) AS posts_with_counts
        GROUP BY
            CASE
                WHEN word_count < 300 THEN 'Short (<300)'
                WHEN word_count >= 300 AND word_count < 600 THEN 'Medium (300-600)'
                WHEN word_count >= 600 AND word_count < 1000 THEN 'Long (600-1000)'
                WHEN word_count >= 1000 AND word_count < 2000 THEN 'Very Long (1000-2000)'
                ELSE 'Epic (2000+)'
            END
        ORDER BY MIN(word_count)
    ),
    'readingTimeDistribution', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'category',
                    CASE
                        WHEN reading_mins < 5 THEN 'Quick Read (<5 min)'
                        WHEN reading_mins >= 5 AND reading_mins < 10 THEN 'Medium Read (5-10 min)'
                        WHEN reading_mins >= 10 AND reading_mins < 20 THEN 'Long Read (10-20 min)'
                        ELSE 'Deep Dive (20+ min)'
                    END,
                'count', COUNT(*)
            )
        )
        FROM (
            SELECT
                ID,
                ROUND((LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1) / 200, 0) AS reading_mins
            FROM wp_posts
            WHERE post_status = 'publish'
            AND post_type = 'post'
            AND YEAR(post_date) = 2025
        ) AS posts_with_reading
        GROUP BY
            CASE
                WHEN reading_mins < 5 THEN 'Quick Read (<5 min)'
                WHEN reading_mins >= 5 AND reading_mins < 10 THEN 'Medium Read (5-10 min)'
                WHEN reading_mins >= 10 AND reading_mins < 20 THEN 'Long Read (10-20 min)'
                ELSE 'Deep Dive (20+ min)'
            END
        ORDER BY MIN(reading_mins)
    ),
    'titleLengthStats', (
        SELECT JSON_OBJECT(
            'average', ROUND(AVG(LENGTH(post_title)), 1),
            'shortest', MIN(LENGTH(post_title)),
            'longest', MAX(LENGTH(post_title))
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
    ),
    'longestPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'words', (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1),
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY LENGTH(post_content) DESC
        LIMIT 1
    ),
    'shortestPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'words', (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1),
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY LENGTH(post_content) ASC
        LIMIT 1
    ),
    'wordsOverTime', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'month', DATE_FORMAT(post_date, '%Y-%m'),
                'monthName', DATE_FORMAT(post_date, '%b'),
                'avgWords', ROUND(AVG(LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1), 0)
            )
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        GROUP BY DATE_FORMAT(post_date, '%Y-%m')
        ORDER BY post_date
    )
) AS content_stats_data;