SELECT JSON_OBJECT(
    'mostEditedPosts', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'title', p.post_title,
                'revisionCount', revision_counts.rev_count,
                'date', DATE_FORMAT(p.post_date, '%Y-%m-%d'),
                'lastModified', DATE_FORMAT(p.post_modified, '%Y-%m-%d')
            )
        )
        FROM (
            SELECT post_parent, COUNT(*) AS rev_count
            FROM wp_posts
            WHERE post_type = 'revision'
            AND post_parent IN (
                SELECT ID
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
            )
            GROUP BY post_parent
            ORDER BY rev_count DESC
            LIMIT 5
        ) AS revision_counts
        JOIN wp_posts p ON revision_counts.post_parent = p.ID
    ),
    'revisionStats', (
        SELECT JSON_OBJECT(
            'avgRevisionsPerPost', ROUND(AVG(rev_count), 1),
            'totalRevisions', SUM(rev_count),
            'postsWithRevisions', COUNT(*),
            'postsWithoutRevisions', (
                SELECT COUNT(*)
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
                AND ID NOT IN (
                    SELECT DISTINCT post_parent
                    FROM wp_posts
                    WHERE post_type = 'revision'
                )
            )
        )
        FROM (
            SELECT post_parent, COUNT(*) AS rev_count
            FROM wp_posts
            WHERE post_type = 'revision'
            AND post_parent IN (
                SELECT ID
                FROM wp_posts
                WHERE post_status = 'publish'
                AND post_type = 'post'
                AND YEAR(post_date) = 2025
            )
            GROUP BY post_parent
        ) AS revision_data
    )
) AS revision_history_data;
