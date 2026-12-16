-- DML examples using the sample data.
-- Run in `waste_management` after loading schema.sql and sample_data.sql.
USE `waste_management`;

START TRANSACTION;

-- Add a collection request.
INSERT INTO collection_requests
    (resident_id, category_id, request_date, pickup_address, estimated_weight_kg, status)
SELECT resident_id, 1, '2026-12-15 15:00:00', address, 25.00, 'Pending'
FROM residents WHERE resident_id = 1;
SET @demo_request_id = IF(ROW_COUNT() = 1, LAST_INSERT_ID(), NULL);
SELECT 'INSERT' AS operation, request_id, estimated_weight_kg, status
FROM collection_requests WHERE request_id = @demo_request_id;

-- Change the estimated weight and cancel the request.
UPDATE collection_requests SET estimated_weight_kg = 30.00
WHERE request_id = @demo_request_id AND status = 'Pending';
SELECT 'UPDATE weight' AS operation, ROW_COUNT() AS affected_rows;
UPDATE collection_requests SET status = 'Cancelled'
WHERE request_id = @demo_request_id AND status = 'Pending';
SELECT 'UPDATE status' AS operation, ROW_COUNT() AS affected_rows;
SELECT request_id, estimated_weight_kg, status
FROM collection_requests WHERE request_id = @demo_request_id;

-- Delete only the demo request if it has no schedule.
DELETE FROM collection_requests
WHERE request_id = @demo_request_id AND status = 'Cancelled'
AND NOT EXISTS (
    SELECT 1 FROM collection_schedules s
    WHERE s.request_id = @demo_request_id
);
SELECT 'DELETE' AS operation, ROW_COUNT() AS affected_rows;

ROLLBACK;
SELECT COUNT(*) AS demo_requests_remaining
FROM collection_requests WHERE request_id = @demo_request_id;

-- Q1. Pending collection requests.
SELECT request_id, resident_id, pickup_address, estimated_weight_kg
FROM collection_requests
WHERE status = 'Pending' ORDER BY request_id;

-- Q2. Available vehicles.
SELECT vehicle_id, registration_number, vehicle_type, capacity_kg
FROM vehicles WHERE status = 'Available' ORDER BY vehicle_id;

-- Q3. Request details with resident and waste category.
SELECT q.request_id, r.full_name, w.category_name, q.status
FROM collection_requests q
JOIN residents r ON r.resident_id = q.resident_id
JOIN waste_categories w ON w.category_id = q.category_id
ORDER BY q.request_id;

-- Q4. Active collection schedules and assignments.
SELECT s.schedule_id, s.request_id, e.full_name, v.registration_number,
       s.scheduled_at, s.status
FROM collection_schedules s
JOIN employees e ON e.employee_id = s.employee_id
JOIN vehicles v ON v.vehicle_id = s.vehicle_id
WHERE s.status IN ('Scheduled', 'In Progress')
ORDER BY s.scheduled_at, s.schedule_id;

-- Q5. Actual collection weight by waste category.
SELECT w.category_name, COUNT(*) AS collections,
       SUM(c.actual_weight_kg) AS collected_kg
FROM collection_records c
JOIN collection_schedules s ON s.schedule_id = c.schedule_id
JOIN collection_requests q ON q.request_id = s.request_id
JOIN waste_categories w ON w.category_id = q.category_id
GROUP BY w.category_id, w.category_name
ORDER BY w.category_id;

-- Q6. Recycling totals, including collections not yet recycled.
SELECT c.collection_id, c.actual_weight_kg,
       COALESCE(SUM(r.recycled_weight_kg), 0) AS recycled_kg,
       COUNT(r.recycling_id) AS batches
FROM collection_records c
LEFT JOIN recycling_records r ON r.collection_id = c.collection_id
GROUP BY c.collection_id, c.actual_weight_kg
ORDER BY c.collection_id;

-- Q7. Residents without an open request.
SELECT r.resident_id, r.full_name
FROM residents r
WHERE NOT EXISTS (
    SELECT 1 FROM collection_requests q
    WHERE q.resident_id = r.resident_id
      AND q.status IN ('Pending', 'Scheduled')
)
ORDER BY r.resident_id;

-- Q8. Collections processed in multiple recycling batches.
SELECT collection_id, COUNT(*) AS batches,
       SUM(recycled_weight_kg) AS recycled_kg
FROM recycling_records
GROUP BY collection_id HAVING COUNT(*) > 1
ORDER BY collection_id;
