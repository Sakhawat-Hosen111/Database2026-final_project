USE waste_management;

-- INDEXING AND PERFORMANCE ANALYSIS


-- SECTION 1: INSPECT EXISTING INDEXES 
-- Display existing indexes in all nine tables.

SHOW INDEX FROM residents;
SHOW INDEX FROM employees;
SHOW INDEX FROM vehicles;
SHOW INDEX FROM waste_categories;
SHOW INDEX FROM collection_requests;
SHOW INDEX FROM collection_schedules;
SHOW INDEX FROM collection_records;
SHOW INDEX FROM recycling_centers;
SHOW INDEX FROM recycling_records;


-- SECTION 2: BASELINE QUERY EXECUTION PLANS
-- QUERY 1: Pending collection requests

EXPLAIN
SELECT
    request_id,
    request_date,
    status
FROM collection_requests
WHERE status = 'Pending'
ORDER BY request_date;

-- QUERY 2: Scheduled collections

EXPLAIN
SELECT
    schedule_id,
    scheduled_at,
    status
FROM collection_schedules
WHERE status = 'Scheduled'
ORDER BY scheduled_at;

-- QUERY 3: Collections within a date range

EXPLAIN
SELECT
    collection_id,
    collected_at,
    actual_weight_kg
FROM collection_records
WHERE collected_at >= '2026-01-01'
AND collected_at < '2027-01-01';

-- QUERY 4: Recycling records within a date range

EXPLAIN
SELECT
    recycling_id,
    recycling_date,
    recycled_weight_kg
FROM recycling_records
WHERE recycling_date >= '2026-01-01'
AND recycling_date < '2027-01-01';

-- SECTION 3: CREATE ADDITIONAL INDEXES

-- INDEX 1: Collection request status and date

SET @index_exists = (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = 'waste_management'
    AND table_name = 'collection_requests'
    AND index_name = 'idx_collection_requests_status_date'
);

SET @sql = IF(
    @index_exists = 0,
    'CREATE INDEX idx_collection_requests_status_date
     ON collection_requests (status, request_date)',
    'SELECT ''Index already exists'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- INDEX 2: Collection schedule status and date

SET @index_exists = (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = 'waste_management'
    AND table_name = 'collection_schedules'
    AND index_name = 'idx_collection_schedules_status_date'
);

SET @sql = IF(
    @index_exists = 0,
    'CREATE INDEX idx_collection_schedules_status_date
     ON collection_schedules (status, scheduled_at)',
    'SELECT ''Index already exists'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- INDEX 3: Collection date

SET @index_exists = (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = 'waste_management'
    AND table_name = 'collection_records'
    AND index_name = 'idx_collection_records_collected_at'
);

SET @sql = IF(
    @index_exists = 0,
    'CREATE INDEX idx_collection_records_collected_at
     ON collection_records (collected_at)',
    'SELECT ''Index already exists'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- INDEX 4: Recycling date

SET @index_exists = (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = 'waste_management'
    AND table_name = 'recycling_records'
    AND index_name = 'idx_recycling_records_recycling_date'
);

SET @sql = IF(
    @index_exists = 0,
    'CREATE INDEX idx_recycling_records_recycling_date
     ON recycling_records (recycling_date)',
    'SELECT ''Index already exists'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- SECTION 4: EXPLAIN AFTER INDEX CREATION. Execute the same queries again and compare the execution plans with Section 2.

-- QUERY 1: Pending collection requests

EXPLAIN
SELECT
    request_id,
    request_date,
    status
FROM collection_requests
WHERE status = 'Pending'
ORDER BY request_date;


-- QUERY 2: Scheduled collections

EXPLAIN
SELECT
    schedule_id,
    scheduled_at,
    status
FROM collection_schedules
WHERE status = 'Scheduled'
ORDER BY scheduled_at;
-- QUERY 3: Collections within a date range

EXPLAIN
SELECT
    collection_id,
    collected_at,
    actual_weight_kg
FROM collection_records
WHERE collected_at >= '2026-01-01'
AND collected_at < '2027-01-01';


-- QUERY 4: Recycling records within a date range

EXPLAIN
SELECT
    recycling_id,
    recycling_date,
    recycled_weight_kg
FROM recycling_records
WHERE recycling_date >= '2026-01-01'
AND recycling_date < '2027-01-01';

-- SECTION 5: VERIFY NEW INDEXES

SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    NON_UNIQUE
FROM information_schema.statistics
WHERE table_schema = 'waste_management'
AND INDEX_NAME IN (
    'idx_collection_requests_status_date',
    'idx_collection_schedules_status_date',
    'idx_collection_records_collected_at',
    'idx_recycling_records_recycling_date'
)
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

