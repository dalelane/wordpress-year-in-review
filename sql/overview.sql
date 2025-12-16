SELECT JSON_OBJECT(
    'totalPosts', COUNT(*),
    'totalWords', SUM(
        (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1)
    ),
    'totalCharacters', SUM(LENGTH(post_content)),
    'averageWordsPerPost', ROUND(AVG(
        (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1)
    ), 0),
    'mostProductiveMonth', (
        SELECT JSON_OBJECT(
            'month', DATE_FORMAT(post_date, '%Y-%m'),
            'monthName', DATE_FORMAT(post_date, '%M %Y'),
            'count', COUNT(*)
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        GROUP BY DATE_FORMAT(post_date, '%Y-%m')
        ORDER BY COUNT(*) DESC
        LIMIT 1
    ),
    'firstPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY post_date ASC
        LIMIT 1
    ),
    'lastPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY post_date DESC
        LIMIT 1
    ),
    'estimatedReadingHours', ROUND(SUM(
        (LENGTH(post_content) - LENGTH(REPLACE(post_content, ' ', '')) + 1) / 200
    ) / 60, 1)
) AS overview_data
FROM wp_posts
WHERE post_status = 'publish'
AND post_type = 'post'
AND YEAR(post_date) = 2025;