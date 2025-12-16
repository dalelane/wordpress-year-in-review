SELECT JSON_OBJECT(
    'categories', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'name', t.name,
                'slug', t.slug,
                'count', COUNT(DISTINCT p.ID)
            )
        )
        FROM wp_posts p
        INNER JOIN wp_term_relationships tr ON p.ID = tr.object_id
        INNER JOIN wp_term_taxonomy tt ON tr.term_taxonomy_id = tt.term_taxonomy_id
        INNER JOIN wp_terms t ON tt.term_id = t.term_id
        WHERE p.post_status = 'publish'
        AND p.post_type = 'post'
        AND YEAR(p.post_date) = 2025
        AND tt.taxonomy = 'category'
        GROUP BY t.term_id
        ORDER BY COUNT(DISTINCT p.ID) DESC
    ),
    'tags', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'name', t.name,
                'slug', t.slug,
                'count', COUNT(DISTINCT p.ID)
            )
        )
        FROM wp_posts p
        INNER JOIN wp_term_relationships tr ON p.ID = tr.object_id
        INNER JOIN wp_term_taxonomy tt ON tr.term_taxonomy_id = tt.term_taxonomy_id
        INNER JOIN wp_terms t ON tt.term_id = t.term_id
        WHERE p.post_status = 'publish'
        AND p.post_type = 'post'
        AND YEAR(p.post_date) = 2025
        AND tt.taxonomy = 'post_tag'
        GROUP BY t.term_id
        ORDER BY COUNT(DISTINCT p.ID) DESC
    ),
    'topTags', (
        SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'name', t.name,
                'count', COUNT(DISTINCT p.ID)
            )
        )
        FROM (
            SELECT t.name, t.term_id
            FROM wp_posts p
            INNER JOIN wp_term_relationships tr ON p.ID = tr.object_id
            INNER JOIN wp_term_taxonomy tt ON tr.term_taxonomy_id = tt.term_taxonomy_id
            INNER JOIN wp_terms t ON tt.term_id = t.term_id
            WHERE p.post_status = 'publish'
            AND p.post_type = 'post'
            AND YEAR(p.post_date) = 2025
            AND tt.taxonomy = 'post_tag'
            GROUP BY t.term_id
            ORDER BY COUNT(DISTINCT p.ID) DESC
            LIMIT 10
        ) AS top_tags
        INNER JOIN wp_terms t ON top_tags.term_id = t.term_id
        INNER JOIN wp_term_taxonomy tt ON t.term_id = tt.term_id
        INNER JOIN wp_term_relationships tr ON tt.term_taxonomy_id = tr.term_taxonomy_id
        INNER JOIN wp_posts p ON tr.object_id = p.ID
        WHERE p.post_status = 'publish'
        AND p.post_type = 'post'
        AND YEAR(p.post_date) = 2025
        GROUP BY t.name
        ORDER BY COUNT(DISTINCT p.ID) DESC
    )
) AS topics_data;