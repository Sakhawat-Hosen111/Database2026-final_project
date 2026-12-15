USE waste_management;


-- QUERY 1: FIND ALL PENDING COLLECTION REQUESTS

SELECT
    cr.request_id,
    r.full_name AS resident_name,
    r.phone,
    wc.category_name,
    cr.request_date,
    cr.pickup_address,
    cr.estimated_weight_kg,
    cr.status
FROM collection_requests cr
INNER JOIN residents r
    ON cr.resident_id = r.resident_id
INNER JOIN waste_categories wc
    ON cr.category_id = wc.category_id
WHERE cr.status = 'Pending'
ORDER BY cr.request_date ASC;


-- QUERY 2: DISPLAY COLLECTION SCHEDULES

SELECT
    cs.schedule_id,
    cr.request_id,
    r.full_name AS resident_name,
    e.full_name AS employee_name,
    v.registration_number,
    v.vehicle_type,
    cs.scheduled_at,
    cs.status
FROM collection_schedules cs
INNER JOIN collection_requests cr
    ON cs.request_id = cr.request_id
INNER JOIN residents r
    ON cr.resident_id = r.resident_id
INNER JOIN employees e
    ON cs.employee_id = e.employee_id
INNER JOIN vehicles v
    ON cs.vehicle_id = v.vehicle_id
WHERE cs.status IN ('Scheduled', 'In Progress')
ORDER BY cs.scheduled_at ASC;



-- QUERY 3: DISPLAY COMPLETED COLLECTION HISTORY

SELECT
    col.collection_id,
    req.request_id,
    r.full_name AS resident_name,
    wc.category_name,
    e.full_name AS employee_name,
    v.registration_number,
    col.collected_at,
    col.actual_weight_kg,
    col.remarks
FROM collection_records col
INNER JOIN collection_schedules cs
    ON col.schedule_id = cs.schedule_id
INNER JOIN collection_requests req
    ON cs.request_id = req.request_id
INNER JOIN residents r
    ON req.resident_id = r.resident_id
INNER JOIN waste_categories wc
    ON req.category_id = wc.category_id
INNER JOIN employees e
    ON cs.employee_id = e.employee_id
INNER JOIN vehicles v
    ON cs.vehicle_id = v.vehicle_id
ORDER BY col.collected_at DESC;


-- QUERY 4: TOTAL COLLECTED WASTE BY CATEGORY

SELECT
    wc.category_id,
    wc.category_name,
    COUNT(col.collection_id) AS total_collections,
    COALESCE(SUM(col.actual_weight_kg), 0)
        AS total_collected_weight,
    COALESCE(AVG(col.actual_weight_kg), 0)
        AS average_collected_weight
FROM waste_categories wc
LEFT JOIN collection_requests req
    ON wc.category_id = req.category_id
LEFT JOIN collection_schedules cs
    ON req.request_id = cs.request_id
LEFT JOIN collection_records col
    ON cs.schedule_id = col.schedule_id
GROUP BY
    wc.category_id,
    wc.category_name
ORDER BY total_collected_weight DESC;



-- QUERY 5: EMPLOYEE COLLECTION PERFORMANCE

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    e.job_role,
    COUNT(col.collection_id) AS completed_collections,
    COALESCE(SUM(col.actual_weight_kg), 0)
        AS total_collected_weight
FROM employees e
LEFT JOIN collection_schedules cs
    ON e.employee_id = cs.employee_id
    AND cs.status = 'Completed'
LEFT JOIN collection_records col
    ON cs.schedule_id = col.schedule_id
GROUP BY
    e.employee_id,
    e.full_name,
    e.job_role
ORDER BY completed_collections DESC;



-- QUERY 6: RECYCLING CENTER PERFORMANCE

SELECT
    rc.center_id,
    rc.center_name,
    rc.location,
    COUNT(rr.recycling_id) AS total_recycling_batches,
    COALESCE(SUM(rr.recycled_weight_kg), 0)
        AS total_recycled_weight
FROM recycling_centers rc
LEFT JOIN recycling_records rr
    ON rc.center_id = rr.center_id
GROUP BY
    rc.center_id,
    rc.center_name,
    rc.location
ORDER BY total_recycled_weight DESC;

-- QUERY 7: FIND COLLECTIONS NOT YET RECYCLED

SELECT
    col.collection_id,
    col.collected_at,
    col.actual_weight_kg
FROM collection_records col
LEFT JOIN recycling_records rr
    ON col.collection_id = rr.collection_id
GROUP BY
    col.collection_id,
    col.collected_at,
    col.actual_weight_kg
HAVING COUNT(rr.recycling_id) = 0
ORDER BY col.collected_at DESC;

-- QUERY 8: FIND RESIDENTS WITH MULTIPLE REQUESTS

SELECT
    r.resident_id,
    r.full_name,
    r.phone,
    COUNT(cr.request_id) AS total_requests
FROM residents r
INNER JOIN collection_requests cr
    ON r.resident_id = cr.resident_id
GROUP BY
    r.resident_id,
    r.full_name,
    r.phone
HAVING COUNT(cr.request_id) > 1
ORDER BY total_requests DESC;


-- QUERY 9: REQUESTS ABOVE AVERAGE ESTIMATED WEIGHT

SELECT
    request_id,
    resident_id,
    estimated_weight_kg,
    status
FROM collection_requests
WHERE estimated_weight_kg >
(
    SELECT AVG(estimated_weight_kg)
    FROM collection_requests
)
ORDER BY estimated_weight_kg DESC;



-- QUERY 10: MONTHLY WASTE COLLECTION SUMMARY


SELECT
    DATE_FORMAT(collected_at, '%Y-%m')
        AS collection_month,
    COUNT(collection_id) AS total_collections,
    SUM(actual_weight_kg) AS total_collected_weight,
    AVG(actual_weight_kg) AS average_collection_weight
FROM collection_records
GROUP BY DATE_FORMAT(collected_at, '%Y-%m')
ORDER BY collection_month;


-- QUERY 11: RECYCLING PROGRESS FOR EACH COLLECTION

SELECT
    col.collection_id,
    col.actual_weight_kg,
    COALESCE(SUM(rr.recycled_weight_kg), 0)
        AS total_recycled_weight,

    col.actual_weight_kg -
        COALESCE(SUM(rr.recycled_weight_kg), 0)
        AS remaining_weight,

    ROUND(
        COALESCE(SUM(rr.recycled_weight_kg), 0)
        * 100 / col.actual_weight_kg,
        2
    ) AS recycling_percentage

FROM collection_records col
LEFT JOIN recycling_records rr
    ON col.collection_id = rr.collection_id
GROUP BY
    col.collection_id,
    col.actual_weight_kg
ORDER BY recycling_percentage DESC;



-- QUERY 12: COLLECTION REQUEST SUMMARY BY STATUS

SELECT
    status,
    COUNT(request_id) AS total_requests,
    AVG(estimated_weight_kg) AS average_estimated_weight,
    SUM(estimated_weight_kg) AS total_estimated_weight
FROM collection_requests
GROUP BY status
ORDER BY total_requests DESC;

