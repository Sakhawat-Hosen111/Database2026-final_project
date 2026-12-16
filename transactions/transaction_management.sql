USE waste_management;

-- TRANSACTION 1: SCHEDULE A COLLECTION
-- This uses the first pending request, free collection employee, and free vehicle.

SET @request_id = (
    SELECT request_id
    FROM collection_requests r
    WHERE r.status = 'Pending'
      AND NOT EXISTS (
          SELECT 1
          FROM collection_schedules s
          WHERE s.request_id = r.request_id
            AND s.status IN ('Scheduled', 'In Progress')
      )
    ORDER BY r.request_id
    LIMIT 1
);

SET @employee_id = (
    SELECT employee_id
    FROM employees e
    WHERE e.job_role IN ('Collection Driver', 'Collection Worker')
      AND NOT EXISTS (
          SELECT 1
          FROM collection_schedules s
          WHERE s.employee_id = e.employee_id
            AND s.status IN ('Scheduled', 'In Progress')
      )
    ORDER BY e.employee_id
    LIMIT 1
);

SET @vehicle_id = (
    SELECT vehicle_id
    FROM vehicles v
    WHERE v.status = 'Available'
      AND NOT EXISTS (
          SELECT 1
          FROM collection_schedules s
          WHERE s.vehicle_id = v.vehicle_id
            AND s.status IN ('Scheduled', 'In Progress')
      )
    ORDER BY v.vehicle_id
    LIMIT 1
);

SET @scheduled_at = DATE_ADD(NOW(), INTERVAL 1 DAY);

SELECT
    @request_id AS request_id,
    @employee_id AS employee_id,
    @vehicle_id AS vehicle_id;

START TRANSACTION;

SELECT request_id, status
FROM collection_requests
WHERE request_id = @request_id
FOR UPDATE;

SELECT employee_id, job_role
FROM employees
WHERE employee_id = @employee_id
FOR UPDATE;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;

SET @request_ok = (
    SELECT COUNT(*)
    FROM collection_requests
    WHERE request_id = @request_id
      AND status = 'Pending'
);

SET @employee_ok = (
    SELECT COUNT(*)
    FROM employees
    WHERE employee_id = @employee_id
      AND job_role IN ('Collection Driver', 'Collection Worker')
);

SET @vehicle_ok = (
    SELECT COUNT(*)
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
      AND status = 'Available'
);

SET @request_active_count = (
    SELECT COUNT(*)
    FROM collection_schedules
    WHERE request_id = @request_id
      AND status IN ('Scheduled', 'In Progress')
);

SET @employee_active_count = (
    SELECT COUNT(*)
    FROM collection_schedules
    WHERE employee_id = @employee_id
      AND status IN ('Scheduled', 'In Progress')
);

SET @vehicle_active_count = (
    SELECT COUNT(*)
    FROM collection_schedules
    WHERE vehicle_id = @vehicle_id
      AND status IN ('Scheduled', 'In Progress')
);

INSERT INTO collection_schedules
    (request_id, employee_id, vehicle_id, scheduled_at, status)
SELECT
    @request_id, @employee_id, @vehicle_id, @scheduled_at, 'Scheduled'
WHERE @request_ok = 1
  AND @employee_ok = 1
  AND @vehicle_ok = 1
  AND @request_active_count = 0
  AND @employee_active_count = 0
  AND @vehicle_active_count = 0;

SET @schedule_inserted = ROW_COUNT();
SET @new_schedule_id = IF(@schedule_inserted = 1, LAST_INSERT_ID(), NULL);

UPDATE collection_requests
SET status = 'Scheduled'
WHERE request_id = @request_id
  AND status = 'Pending'
  AND @schedule_inserted = 1;

SET @request_updated = ROW_COUNT();

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
  AND status = 'Available'
  AND @request_updated = 1;

SET @vehicle_updated = ROW_COUNT();

SELECT
    @schedule_inserted AS schedule_inserted,
    @new_schedule_id AS new_schedule_id,
    @request_updated AS request_updated,
    @vehicle_updated AS vehicle_reserved;

COMMIT;


-- TRANSACTION 2: COMPLETE THE COLLECTION

SET @schedule_id = @new_schedule_id;
SET @request_id = NULL;
SET @vehicle_id = NULL;
SET @new_collection_id = NULL;
SET @actual_weight_kg = 25.00;
SET @remarks = 'Collection completed';

START TRANSACTION;

SELECT schedule_id
FROM collection_schedules
WHERE schedule_id = @schedule_id
FOR UPDATE;

SET @request_id = (
    SELECT request_id
    FROM collection_schedules
    WHERE schedule_id = @schedule_id
);

SET @vehicle_id = (
    SELECT vehicle_id
    FROM collection_schedules
    WHERE schedule_id = @schedule_id
);

SELECT request_id
FROM collection_requests
WHERE request_id = @request_id
FOR UPDATE;

SELECT vehicle_id
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;

SET @schedule_ok = (
    SELECT COUNT(*)
    FROM collection_schedules
    WHERE schedule_id = @schedule_id
      AND status IN ('Scheduled', 'In Progress')
);

SET @request_ok = (
    SELECT COUNT(*)
    FROM collection_requests
    WHERE request_id = @request_id
      AND status = 'Scheduled'
);

SET @vehicle_ok = (
    SELECT COUNT(*)
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
      AND status = 'In Use'
);

SET @capacity_kg = (
    SELECT capacity_kg
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
);

SET @existing_record = (
    SELECT COUNT(*)
    FROM collection_records
    WHERE schedule_id = @schedule_id
);

SET @weight_valid = IF(
    @actual_weight_kg > 0
    AND @actual_weight_kg <= @capacity_kg,
    1, 0
);

INSERT INTO collection_records
    (schedule_id, actual_weight_kg, remarks)
SELECT
    @schedule_id, @actual_weight_kg, @remarks
WHERE @schedule_ok = 1
  AND @request_ok = 1
  AND @vehicle_ok = 1
  AND @existing_record = 0
  AND @weight_valid = 1;

SET @collection_inserted = ROW_COUNT();
SET @new_collection_id = IF(@collection_inserted = 1, LAST_INSERT_ID(), NULL);

UPDATE collection_schedules
SET status = 'Completed'
WHERE schedule_id = @schedule_id
  AND status IN ('Scheduled', 'In Progress')
  AND @collection_inserted = 1;

SET @schedule_updated = ROW_COUNT();

UPDATE collection_requests
SET status = 'Collected'
WHERE request_id = @request_id
  AND status = 'Scheduled'
  AND @schedule_updated = 1;

SET @request_updated = ROW_COUNT();

UPDATE vehicles
SET status = 'Available'
WHERE vehicle_id = @vehicle_id
  AND status = 'In Use'
  AND @request_updated = 1;

SET @vehicle_released = ROW_COUNT();

SELECT
    @collection_inserted AS collection_inserted,
    @new_collection_id AS new_collection_id,
    @schedule_updated AS schedule_completed,
    @request_updated AS request_updated,
    @vehicle_released AS vehicle_released;

COMMIT;


-- TRANSACTION 3: RECORD RECYCLING

SET @collection_id = @new_collection_id;
SET @center_id = 2;
SET @employee_id = 7;
SET @recycled_weight_kg = 10.00;
SET @remarks = 'Recycling completed';

START TRANSACTION;

SELECT collection_id
FROM collection_records
WHERE collection_id = @collection_id
FOR UPDATE;

SET @actual_weight = (
    SELECT actual_weight_kg
    FROM collection_records
    WHERE collection_id = @collection_id
);

SET @recyclable = (
    SELECT COUNT(*)
    FROM collection_records cr
    JOIN collection_schedules cs
        ON cs.schedule_id = cr.schedule_id
    JOIN collection_requests req
        ON req.request_id = cs.request_id
    JOIN waste_categories wc
        ON wc.category_id = req.category_id
    WHERE cr.collection_id = @collection_id
      AND wc.is_recyclable = 1
);

SET @center_exists = (
    SELECT COUNT(*)
    FROM recycling_centers
    WHERE center_id = @center_id
);

SET @employee_exists = (
    SELECT COUNT(*)
    FROM employees
    WHERE employee_id = @employee_id
      AND job_role = 'Recycling Staff'
);

SET @already_recycled = (
    SELECT COALESCE(SUM(recycled_weight_kg), 0)
    FROM recycling_records
    WHERE collection_id = @collection_id
);

SET @weight_valid = IF(
    @recycled_weight_kg > 0
    AND (@already_recycled + @recycled_weight_kg) <= @actual_weight,
    1, 0
);

INSERT INTO recycling_records
    (collection_id, center_id, employee_id, recycling_date,
     recycled_weight_kg, remarks)
SELECT
    @collection_id, @center_id, @employee_id, CURDATE(),
    @recycled_weight_kg, @remarks
WHERE @collection_id IS NOT NULL
  AND @recyclable = 1
  AND @center_exists = 1
  AND @employee_exists = 1
  AND @weight_valid = 1;

SET @recycling_inserted = ROW_COUNT();

SELECT
    @collection_id AS collection_id,
    @actual_weight AS collected_weight_kg,
    @already_recycled AS previous_recycled_kg,
    @recycled_weight_kg AS new_recycled_kg,
    @weight_valid AS weight_valid,
    @recycling_inserted AS recycling_inserted;

COMMIT;


-- TRANSACTION 4: SAVEPOINT AND ROLLBACK

START TRANSACTION;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;

SAVEPOINT before_vehicle_update;

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
  AND status = 'Available';

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;

ROLLBACK TO SAVEPOINT before_vehicle_update;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;

COMMIT;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;
