
USE waste_management;

DELIMITER //

-- PROCEDURE 1: RETRIEVE RESIDENT COLLECTION HISTORY

DROP PROCEDURE IF EXISTS sp_resident_collection_history//

CREATE PROCEDURE sp_resident_collection_history(
    IN p_resident_id INT
)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN

    IF p_resident_id IS NULL OR p_resident_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid resident ID';
    END IF;

    SELECT
        r.resident_id,
        r.full_name AS resident_name,
        req.request_id,
        wc.category_name,
        req.request_date,
        req.pickup_address,
        req.estimated_weight_kg,
        req.status AS request_status,
        cs.scheduled_at,
        cs.status AS schedule_status,
        col.collected_at,
        col.actual_weight_kg

    FROM residents r

    LEFT JOIN collection_requests req
        ON r.resident_id = req.resident_id

    LEFT JOIN waste_categories wc
        ON req.category_id = wc.category_id

    LEFT JOIN collection_schedules cs
        ON req.request_id = cs.request_id

    LEFT JOIN collection_records col
        ON cs.schedule_id = col.schedule_id

    WHERE r.resident_id = p_resident_id

    ORDER BY req.request_date DESC;

END//


-- PROCEDURE 2: RETRIEVE COLLECTION DETAILS BY REQUEST ID

DROP PROCEDURE IF EXISTS sp_collection_details//

CREATE PROCEDURE sp_collection_details(
    IN p_request_id INT
)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN

    IF p_request_id IS NULL OR p_request_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid collection request ID';
    END IF;

    SELECT
        req.request_id,
        r.full_name AS resident_name,
        r.phone,
        wc.category_name,
        req.pickup_address,
        req.estimated_weight_kg,
        req.status AS request_status,

        cs.schedule_id,
        cs.scheduled_at,
        cs.status AS schedule_status,

        e.full_name AS employee_name,
        v.registration_number,
        v.vehicle_type,

        col.collection_id,
        col.collected_at,
        col.actual_weight_kg,
        col.remarks AS collection_remarks

    FROM collection_requests req

    INNER JOIN residents r
        ON req.resident_id = r.resident_id

    INNER JOIN waste_categories wc
        ON req.category_id = wc.category_id

    LEFT JOIN collection_schedules cs
        ON req.request_id = cs.request_id

    LEFT JOIN employees e
        ON cs.employee_id = e.employee_id

    LEFT JOIN vehicles v
        ON cs.vehicle_id = v.vehicle_id

    LEFT JOIN collection_records col
        ON cs.schedule_id = col.schedule_id

    WHERE req.request_id = p_request_id

    ORDER BY cs.scheduled_at DESC;

END//


-- PROCEDURE 3: GENERATE RECYCLING CENTER SUMMARY

DROP PROCEDURE IF EXISTS sp_recycling_center_summary//

CREATE PROCEDURE sp_recycling_center_summary(
    IN p_center_id INT
)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN

    IF p_center_id IS NOT NULL AND p_center_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid recycling center ID';
    END IF;

    SELECT
        rc.center_id,
        rc.center_name,
        rc.location,
        rc.daily_capacity_kg,

        COUNT(rr.recycling_id) AS total_recycling_batches,

        COUNT(DISTINCT rr.collection_id)
            AS total_collections_processed,

        COALESCE(SUM(rr.recycled_weight_kg), 0)
            AS total_recycled_weight,

        COALESCE(AVG(rr.recycled_weight_kg), 0)
            AS average_batch_weight

    FROM recycling_centers rc

    LEFT JOIN recycling_records rr
        ON rc.center_id = rr.center_id

    WHERE p_center_id IS NULL
        OR rc.center_id = p_center_id

    GROUP BY
        rc.center_id,
        rc.center_name,
        rc.location,
        rc.daily_capacity_kg

    ORDER BY total_recycled_weight DESC;

END//


-- PROCEDURE 4: GENERATE WASTE COLLECTION SUMMARY BY CATEGORY

DROP PROCEDURE IF EXISTS sp_category_collection_summary//

CREATE PROCEDURE sp_category_collection_summary(
    IN p_category_id INT
)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN

    IF p_category_id IS NOT NULL AND p_category_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid waste category ID';
    END IF;

    SELECT
        wc.category_id,
        wc.category_name,
        wc.is_recyclable,

        COUNT(DISTINCT req.request_id)
            AS total_requests,

        COUNT(DISTINCT CASE
            WHEN req.status = 'Collected'
            THEN req.request_id
        END) AS collected_requests,

        COUNT(DISTINCT col.collection_id)
            AS completed_collections,

        COALESCE(SUM(col.actual_weight_kg), 0)
            AS total_collected_weight

    FROM waste_categories wc

    LEFT JOIN collection_requests req
        ON wc.category_id = req.category_id

    LEFT JOIN collection_schedules cs
        ON req.request_id = cs.request_id

    LEFT JOIN collection_records col
        ON cs.schedule_id = col.schedule_id

    WHERE p_category_id IS NULL
        OR wc.category_id = p_category_id

    GROUP BY
        wc.category_id,
        wc.category_name,
        wc.is_recyclable

    ORDER BY total_collected_weight DESC;

END//

DELIMITER ;
