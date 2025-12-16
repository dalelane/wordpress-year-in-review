SELECT JSON_OBJECT(
    'mediaBreakdown', (
        SELECT JSON_ARRAYAGG(media_data)
        FROM (
            SELECT JSON_OBJECT(
                'type', media_type,
                'count', COUNT(*)
            ) AS media_data
            FROM (
                SELECT
                    CASE
                        WHEN post_content LIKE '%<img%' AND post_content LIKE '%youtube%' THEN 'Images & Video'
                        WHEN post_content LIKE '%<img%' THEN 'Images Only'
                        WHEN post_content LIKE '%youtube%' OR post_content LIKE '%<video%' OR post_content LIKE '%<iframe%' THEN 'Video Only'
                        ELSE 'No Media'
                    END AS media_type
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
            ) AS media_categorized
            GROUP BY media_type
        ) AS media_breakdown
    ),
    'imageDistribution', (
        SELECT JSON_ARRAYAGG(img_data)
        FROM (
            SELECT JSON_OBJECT(
                'category',
                    CASE
                        WHEN img_count = 0 THEN 'No images'
                        WHEN img_count = 1 THEN '1 image'
                        WHEN img_count >= 2 AND img_count <= 5 THEN '2-5 images'
                        WHEN img_count >= 6 AND img_count <= 10 THEN '6-10 images'
                        ELSE '10+ images'
                    END,
                'count', COUNT(*)
            ) AS img_data
            FROM (
                SELECT
                    ID,
                    (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<img', ''))) / 4 AS img_count
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
            ) AS img_counts
            GROUP BY
                CASE
                    WHEN img_count = 0 THEN 'No images'
                    WHEN img_count = 1 THEN '1 image'
                    WHEN img_count >= 2 AND img_count <= 5 THEN '2-5 images'
                    WHEN img_count >= 6 AND img_count <= 10 THEN '6-10 images'
                    ELSE '10+ images'
                END
            ORDER BY MIN(img_count)
        ) AS image_distribution
    ),
    'mostImageRichPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'imageCount', (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<img', ''))) / 4,
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<img', ''))) DESC
        LIMIT 1
    ),
    'codeStats', (
        SELECT JSON_OBJECT(
            'postsWithCode', SUM(CASE WHEN post_content LIKE '%<code%' OR post_content LIKE '%<pre%' THEN 1 ELSE 0 END),
            'postsWithoutCode', SUM(CASE WHEN post_content NOT LIKE '%<code%' AND post_content NOT LIKE '%<pre%' THEN 1 ELSE 0 END),
            'percentageWithCode', ROUND(100.0 * SUM(CASE WHEN post_content LIKE '%<code%' OR post_content LIKE '%<pre%' THEN 1 ELSE 0 END) / COUNT(*), 1)
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
    ),
    'mostCodeHeavyPost', (
        SELECT JSON_OBJECT(
            'title', post_title,
            'codeBlocks',
                (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<code', ''))) / 5 +
                (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<pre', ''))) / 4,
            'date', DATE_FORMAT(post_date, '%Y-%m-%d')
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
        ORDER BY (
            (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<code', ''))) / 5 +
            (LENGTH(post_content) - LENGTH(REPLACE(post_content, '<pre', ''))) / 4
        ) DESC
        LIMIT 1
    )
) AS media_analysis_data;