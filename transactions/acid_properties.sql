USE waste_management;

-- ACID PROPERTY 1: ATOMICITY


-- 1. Select a pending collection request

SET @request_id = (
    SELECT request_id
    FROM collection_requests
    WHERE status = 'Pending'
    ORDER BY request_date, request_id
    LIMIT 1
);

-- 2. Select an available vehicle

SET @vehicle_id = (
    SELECT vehicle_id
    FROM vehicles
    WHERE status = 'Available'
    ORDER BY vehicle_id
    LIMIT 1
);

-- 3. Verify selected records

SELECT
    @request_id AS selected_request_id,
    @vehicle_id AS selected_vehicle_id;


-- 4. Start the transaction

START TRANSACTION;


-- 5. Lock the selected records

SELECT request_id, status
FROM collection_requests
WHERE request_id = @request_id
FOR UPDATE;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;


-- 6. Update collection request

UPDATE collection_requests
SET status = 'Scheduled'
WHERE request_id = @request_id
AND status = 'Pending';

SET @request_updated = ROW_COUNT();


-- 7. Update vehicle status

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
AND status = 'Available'
AND @request_updated = 1;

SET @vehicle_updated = ROW_COUNT();


-- 8. Check temporary transaction results

SELECT
    @request_updated AS request_updated,
    @vehicle_updated AS vehicle_updated;


-- 9. View temporary changes

SELECT request_id, status
FROM collection_requests
WHERE request_id = @request_id;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- 10. Roll back the entire transaction

ROLLBACK;


-- 11. Verify original values are restored

SELECT request_id, status
FROM collection_requests
WHERE request_id = @request_id;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;



-- ACID PROPERTY 2: CONSISTENCY


USE waste_management;


-- 1. Verify existing CHECK constraints

SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    cc.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
JOIN information_schema.CHECK_CONSTRAINTS cc
    ON tc.CONSTRAINT_SCHEMA = cc.CONSTRAINT_SCHEMA
    AND tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'waste_management'
AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME;


-- 2. Verify foreign key constraints

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'waste_management'
AND CONSTRAINT_TYPE = 'FOREIGN KEY'
ORDER BY TABLE_NAME;


-- 3. Verify unique constraints

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'waste_management'
AND CONSTRAINT_TYPE = 'UNIQUE'
ORDER BY TABLE_NAME;


-- 4. Verify primary key constraints

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'waste_management'
AND CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY TABLE_NAME;


-- CONSISTENCY TEST

-- 5. Verify invalid capacity and weight values

SELECT
    'vehicles.capacity_kg' AS validation_rule,
    COUNT(*) AS invalid_records
FROM vehicles
WHERE capacity_kg IS NULL OR capacity_kg <= 0

UNION ALL

SELECT
    'collection_requests.estimated_weight_kg',
    COUNT(*)
FROM collection_requests
WHERE estimated_weight_kg < 0

UNION ALL

SELECT
    'collection_records.actual_weight_kg',
    COUNT(*)
FROM collection_records
WHERE actual_weight_kg < 0

UNION ALL

SELECT
    'recycling_records.recycled_weight_kg',
    COUNT(*)
FROM recycling_records
WHERE recycled_weight_kg < 0;



-- ACID PROPERTY 3: ISOLATION


-- IMPORTANT:
-- This section must be executed using two separate
-- MySQL Workbench connections.
-- Do not execute both sessions at the same time.


-- First, identify an available vehicle

SELECT vehicle_id, status
FROM vehicles
WHERE status = 'Available'
ORDER BY vehicle_id
LIMIT 1;


-- SESSION A: ADMINISTRATOR A

USE waste_management;

-- Replace 1 with the available vehicle ID obtained above

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

SET @vehicle_id = 1;

SET @original_vehicle_status = (
    SELECT status
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
);

START TRANSACTION;


-- 1. Lock the vehicle record

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;


-- 2. Temporarily reserve the vehicle

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
AND status = 'Available';

SET @rows_updated = ROW_COUNT();


-- 3. Verify the temporary update

SELECT @rows_updated AS rows_updated;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- STOP HERE.
-- Keep this transaction open.
-- Execute SESSION B before committing SESSION A.



-- SESSION B: ADMINISTRATOR B

-- Open a second MySQL Workbench connection.

USE waste_management;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Use the same vehicle ID as SESSION A

SET @vehicle_id = 1;

START TRANSACTION;


-- 1. Read the vehicle status before SESSION A commits

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- 2. End SESSION B transaction

COMMIT;


-- STOP HERE.
-- Return to SESSION A and execute COMMIT.
-- Then execute the following query in SESSION B.



-- SESSION B: VERIFY COMMITTED CHANGES

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- SESSION A: COMMIT THE TRANSACTION

-- Execute this in SESSION A after SESSION B's first read.

COMMIT;


-- SESSION A: RESTORE ORIGINAL VEHICLE STATUS

-- Execute after SESSION B verifies the committed change.

START TRANSACTION;

UPDATE vehicles
SET status = @original_vehicle_status
WHERE vehicle_id = @vehicle_id;

COMMIT;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;



-- ACID PROPERTY 4: DURABILITY


USE waste_management;


-- STEP 1: Select a vehicle and check its original status

SET @vehicle_id = (
    SELECT vehicle_id
    FROM vehicles
    WHERE status <> 'Maintenance'
    ORDER BY vehicle_id
    LIMIT 1
);

SET @original_vehicle_status = (
    SELECT status
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
);

SELECT
    @vehicle_id AS selected_vehicle_id,
    @original_vehicle_status AS original_status;


-- STEP 2: Start a transaction

START TRANSACTION;


-- STEP 3: Update vehicle status

UPDATE vehicles
SET status = 'Maintenance'
WHERE vehicle_id = @vehicle_id
AND status <> 'Maintenance';


-- STEP 4: Check affected rows

SET @affected_rows = ROW_COUNT();

SELECT @affected_rows AS affected_rows;


-- STEP 5: Permanently save the change

COMMIT;


-- STEP 6: Verify the committed change

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- STEP 7: Restore the original vehicle status

START TRANSACTION;

UPDATE vehicles
SET status = @original_vehicle_status
WHERE vehicle_id = @vehicle_id;

COMMIT;


-- STEP 8: Verify the final database status

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;
