WITH filtered_gigs AS (
    SELECT
        id,
        start_datetime,
        end_datetime
    FROM gigs
    WHERE account = '019f950b-ce12-f8ba-c864-4c82b9467dff'
      AND status <> 'cancelled'
      AND start_datetime >= DATE '2026-07-27'
      AND start_datetime <  DATE '2026-07-28'
),
boundaries AS (
    SELECT
        gig.id,
        boundary.datetime,
        boundary.kind
    FROM filtered_gigs AS gig
    CROSS JOIN LATERAL (
        VALUES
            (gig.start_datetime, 'start'),
            (gig.end_datetime,   'end')
    ) AS boundary(datetime, kind)
    WHERE boundary.datetime IS NOT NULL
)
SELECT
    datetime AS interval_start,
    LEAD(datetime) OVER (
        ORDER BY datetime, id, kind
    ) AS interval_end
FROM boundaries
ORDER BY datetime, id, kind;