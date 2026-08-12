WITH active_windows AS (
    SELECT
        gigs.id AS gig_id,
        vehicles.vin,
        gigs.start_datetime,
        gigs.end_datetime
    FROM public.gigs
    JOIN public.vehicles
        ON vehicles.account = gigs.account
    WHERE gigs.status <> 'cancelled'
      AND gigs.employer ILIKE '%uber%'
      AND gigs.start_datetime IS NOT NULL
      AND gigs.end_datetime IS NOT NULL
      AND vehicles.vin IS NOT NULL
),
boundaries AS (
    SELECT
        active_windows.vin,
        active_windows.start_datetime AS datetime
    FROM active_windows

    UNION ALL

    SELECT
        active_windows.vin,
        active_windows.end_datetime AS datetime
    FROM active_windows
),
intervals AS (
    SELECT
        vin,
        datetime AS interval_start,
        LEAD(datetime) OVER (
            PARTITION BY vin
            ORDER BY datetime
        ) AS interval_end
    FROM (
        SELECT DISTINCT
            vin,
            datetime
        FROM boundaries
    ) AS unique_boundaries
),
labeled_intervals AS (
    SELECT
        intervals.vin,
        intervals.interval_start,
        intervals.interval_end,
        ARRAY_AGG(active_windows.gig_id ORDER BY active_windows.gig_id)
            FILTER (WHERE active_windows.gig_id IS NOT NULL) AS active_gig_ids,
        CASE
            WHEN COUNT(active_windows.vin) > 0
            THEN 'active'
            ELSE 'inactive'
        END AS activity_status
    FROM intervals
    LEFT JOIN active_windows
        ON active_windows.vin = intervals.vin
       AND active_windows.start_datetime < intervals.interval_end
       AND active_windows.end_datetime > intervals.interval_start
    WHERE intervals.interval_end IS NOT NULL
      AND intervals.interval_start < intervals.interval_end
    GROUP BY
        intervals.vin,
        intervals.interval_start,
        intervals.interval_end
)
SELECT
    labeled_intervals.vin,
    labeled_intervals.interval_start,
    labeled_intervals.interval_end,
    labeled_intervals.activity_status,
    labeled_intervals.active_gig_ids,
    drive_detail_breakdown.time AS gps_time,
    drive_detail_breakdown.status AS gps_status,
    drive_detail_breakdown.lat_lng,
    drive_detail_breakdown.speed_mph,
    drive_detail_breakdown.distance_traveled_mi,
    drive_detail_breakdown.odometer_mi
FROM labeled_intervals
LEFT JOIN public.drive_detail_breakdown
    ON drive_detail_breakdown.device = labeled_intervals.vin
   AND drive_detail_breakdown.time >= labeled_intervals.interval_start
   AND drive_detail_breakdown.time < labeled_intervals.interval_end
ORDER BY
    labeled_intervals.vin,
    labeled_intervals.interval_start,
    drive_detail_breakdown.time;
