USE waste_management;

-- TEST 1: PREVENT DOUBLE BOOKING
-- Used two separate Workbench connections.
-- This test uses vehicle 6 from the sample data.

-- SESSION A
USE waste_management;

SET @vehicle_id = 6;

SET @original_vehicle_status = (
    SELECT status
    FROM vehicles
    WHERE vehicle_id = @vehicle_id
);

START TRANSACTION;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id
FOR UPDATE;

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
  AND status = 'Available';

SELECT ROW_COUNT() AS session_a_updated_rows;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;

-- Stop here. Keep SESSION A open.


-- SESSION B
-- Run this in the second connection.
-- The UPDATE will wait because SESSION A holds the lock.

USE waste_management;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET @vehicle_id = 6;

START TRANSACTION;

UPDATE vehicles
SET status = 'In Use'
WHERE vehicle_id = @vehicle_id
  AND status = 'Available';

-- The UPDATE above is waiting.
-- Switch to SESSION A and run COMMIT.
-- Then return to SESSION B.


-- SESSION A
COMMIT;


-- SESSION B
-- After the UPDATE finishes, run these statements.

SET @session_b_updated_rows = ROW_COUNT();

SELECT @session_b_updated_rows AS session_b_updated_rows;

COMMIT;

-- SESSION B should update 0 rows.


-- SESSION A
-- Restore the original vehicle status.

START TRANSACTION;

UPDATE vehicles
SET status = @original_vehicle_status
WHERE vehicle_id = @vehicle_id;

COMMIT;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = @vehicle_id;


-- TEST 2: PREVENT A LOST UPDATE
-- Two sessions add weight to the same collection record.
-- Both changes should be included.

-- SESSION A
USE waste_management;

SET @collection_id = 1;

SET @original_weight = (
    SELECT actual_weight_kg
    FROM collection_records
    WHERE collection_id = @collection_id
);

START TRANSACTION;

UPDATE collection_records
SET actual_weight_kg = actual_weight_kg + 5
WHERE collection_id = @collection_id;

SELECT collection_id, actual_weight_kg
FROM collection_records
WHERE collection_id = @collection_id;

-- Stop here. Keep SESSION A open.


-- SESSION B
-- Run this in the second connection.
-- The UPDATE will wait for SESSION A.

USE waste_management;

SET @collection_id = 1;

START TRANSACTION;

UPDATE collection_records
SET actual_weight_kg = actual_weight_kg + 10
WHERE collection_id = @collection_id;

-- The UPDATE above is waiting.
-- Switch to SESSION A and run COMMIT.
-- Then return to SESSION B.


-- SESSION A
COMMIT;


-- SESSION B
-- After the UPDATE finishes, check the final value.

SELECT collection_id, actual_weight_kg
FROM collection_records
WHERE collection_id = @collection_id;

COMMIT;


-- SESSION A
-- Restore the original weight.

START TRANSACTION;

UPDATE collection_records
SET actual_weight_kg = @original_weight
WHERE collection_id = @collection_id;

COMMIT;

SELECT collection_id, actual_weight_kg
FROM collection_records
WHERE collection_id = @collection_id;


-- TEST 3: DEADLOCK
-- This test only locks rows. It does not change their values.

-- SESSION A: FIRST LOCK

USE waste_management;

START TRANSACTION;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = 6
FOR UPDATE;

-- Stop here.


-- SESSION B: FIRST LOCK

USE waste_management;

START TRANSACTION;

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = 7
FOR UPDATE;

-- Stop here.


-- SESSION A: REQUEST THE SECOND LOCK
-- This query waits for SESSION B.

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = 7
FOR UPDATE;


-- SESSION B: REQUEST THE SECOND LOCK
-- This creates a deadlock. MySQL rolls back one transaction.

SELECT vehicle_id, status
FROM vehicles
WHERE vehicle_id = 6
FOR UPDATE;


-- Check the deadlock details.

SHOW ENGINE INNODB STATUS;

-- Commit the transaction that survived.
-- The transaction chosen as the deadlock victim is rolled back by MySQL.
-- If a transaction is still open, run ROLLBACK in that connection.


-- TEST 4: TRANSACTION ISOLATION LEVELS

USE waste_management;

SELECT
    @@GLOBAL.transaction_isolation AS global_isolation,
    @@SESSION.transaction_isolation AS session_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT @@SESSION.transaction_isolation AS current_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT @@SESSION.transaction_isolation AS current_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT @@SESSION.transaction_isolation AS current_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT @@SESSION.transaction_isolation AS current_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT @@SESSION.transaction_isolation AS restored_isolation;
