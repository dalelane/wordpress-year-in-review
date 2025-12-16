SELECT JSON_OBJECT(
    'punctuationPersonality', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'type', punct_type,
                'count', cnt
            )
        )
        FROM (
            SELECT punct_type, COUNT(*) AS cnt
            FROM (
                SELECT 'Exclamation Marks' AS punct_type
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_content LIKE '%!%'

                UNION ALL

                SELECT 'Question Marks'
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_content LIKE '%?%'

                UNION ALL

                SELECT 'Quotes'
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND (post_content LIKE '%"%' OR post_content LIKE "%'%")
            ) raw_punct
            GROUP BY punct_type
        ) punct_counts
    ),
    'formattingHabits', (
        SELECT JSON_OBJECT(
            'postsWithLists', SUM(CASE WHEN post_content LIKE '%<ul%' OR post_content LIKE '%<ol%' THEN 1 ELSE 0 END),
            'postsWithBlockquotes', SUM(CASE WHEN post_content LIKE '%<blockquote%' THEN 1 ELSE 0 END),
            'postsWithHeadings', SUM(CASE WHEN post_content LIKE '%<h2%' OR post_content LIKE '%<h3%' OR post_content LIKE '%<h4%' THEN 1 ELSE 0 END),
            'postsWithEmphasis', SUM(CASE WHEN post_content LIKE '%<strong%' OR post_content LIKE '%<em%' OR post_content LIKE '%<b>%' OR post_content LIKE '%<i>%' THEN 1 ELSE 0 END)
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
    ),
    'linkBehavior', (
        SELECT JSON_OBJECT(
            'avgLinksPerPost', ROUND(AVG((LENGTH(post_content) - LENGTH(REPLACE(post_content, '<a ', ''))) / 3), 1),
            'postsWithNoLinks', SUM(CASE WHEN post_content NOT LIKE '%<a %' THEN 1 ELSE 0 END),
            'postsWithLinks', SUM(CASE WHEN post_content LIKE '%<a %' THEN 1 ELSE 0 END)
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
    ),
    'headingUsage', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'level', heading_level,
                'count', cnt
            )
        )
        FROM (
            SELECT heading_level, COUNT(*) AS cnt
            FROM (
                SELECT 'H2' AS heading_level
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_content LIKE '%<h2%'

                UNION ALL

                SELECT 'H3'
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_content LIKE '%<h3%'

                UNION ALL

                SELECT 'H4'
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_content LIKE '%<h4%'
            ) raw_headings
            GROUP BY heading_level
        ) heading_counts
    ),
    'titleAnalysis', (
        SELECT JSON_OBJECT(
            'titlesWithQuestions', SUM(CASE WHEN post_title LIKE '%?%' THEN 1 ELSE 0 END),
            'titlesWithExclamations', SUM(CASE WHEN post_title LIKE '%!%' THEN 1 ELSE 0 END),
            'mostCommonFirstWord', (
                SELECT SUBSTRING_INDEX(post_title, ' ', 1) AS first_word
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND post_title != ''
                GROUP BY first_word
                ORDER BY COUNT(*) DESC
                LIMIT 1
            )
        )
        FROM wp_posts
        WHERE post_status = 'publish'
        AND post_type = 'post'
        AND YEAR(post_date) = 2025
    )
) AS style_analysis_data;