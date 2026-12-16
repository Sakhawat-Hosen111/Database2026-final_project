
-- DATABASE RECOVERY VERIFICATION


-- Original database: waste_management

-- Restored test database: waste_management_restore_test

-- SECTION 1: VERIFY DATABASE EXISTENCE

SHOW DATABASES;



-- SECTION 2: VERIFY TABLE EXISTENCE

SHOW TABLES FROM waste_management;

SHOW TABLES FROM waste_management_restore_test;

-- SECTION 3: VERIFY ALL NINE TABLES

SELECT
    expected.table_name,

    CASE
        WHEN original.table_name IS NOT NULL
        THEN 'PRESENT'
        ELSE 'MISSING'
    END AS original_database,

    CASE
        WHEN restored.table_name IS NOT NULL
        THEN 'PRESENT'
        ELSE 'MISSING'
    END AS restored_database

FROM
(
    SELECT 'residents' AS table_name
    UNION ALL SELECT 'employees'
    UNION ALL SELECT 'vehicles'
    UNION ALL SELECT 'waste_categories'
    UNION ALL SELECT 'collection_requests'
    UNION ALL SELECT 'collection_schedules'
    UNION ALL SELECT 'collection_records'
    UNION ALL SELECT 'recycling_centers'
    UNION ALL SELECT 'recycling_records'
) AS expected

LEFT JOIN information_schema.tables original
    ON original.table_schema = 'waste_management'
    AND original.table_name = expected.table_name
    AND original.table_type = 'BASE TABLE'

LEFT JOIN information_schema.tables restored
    ON restored.table_schema = 'waste_management_restore_test'
    AND restored.table_name = expected.table_name
    AND restored.table_type = 'BASE TABLE'

ORDER BY expected.table_name;

-- SECTION 4: COMPARE RECORD COUNTS

SELECT
    'residents' AS table_name,
    (SELECT COUNT(*) FROM waste_management.residents)
        AS original_records,
    (SELECT COUNT(*) FROM waste_management_restore_test.residents)
        AS restored_records

UNION ALL

SELECT
    'employees',
    (SELECT COUNT(*) FROM waste_management.employees),
    (SELECT COUNT(*) FROM waste_management_restore_test.employees)

UNION ALL

SELECT
    'vehicles',
    (SELECT COUNT(*) FROM waste_management.vehicles),
    (SELECT COUNT(*) FROM waste_management_restore_test.vehicles)

UNION ALL

SELECT
    'waste_categories',
    (SELECT COUNT(*) FROM waste_management.waste_categories),
    (SELECT COUNT(*) FROM waste_management_restore_test.waste_categories)

UNION ALL

SELECT
    'collection_requests',
    (SELECT COUNT(*) FROM waste_management.collection_requests),
    (SELECT COUNT(*) FROM waste_management_restore_test.collection_requests)

UNION ALL

SELECT
    'collection_schedules',
    (SELECT COUNT(*) FROM waste_management.collection_schedules),
    (SELECT COUNT(*) FROM waste_management_restore_test.collection_schedules)

UNION ALL

SELECT
    'collection_records',
    (SELECT COUNT(*) FROM waste_management.collection_records),
    (SELECT COUNT(*) FROM waste_management_restore_test.collection_records)

UNION ALL

SELECT
    'recycling_centers',
    (SELECT COUNT(*) FROM waste_management.recycling_centers),
    (SELECT COUNT(*) FROM waste_management_restore_test.recycling_centers)

UNION ALL

SELECT
    'recycling_records',
    (SELECT COUNT(*) FROM waste_management.recycling_records),
    (SELECT COUNT(*) FROM waste_management_restore_test.recycling_records);


-- SECTION 5: VERIFY STORAGE ENGINES

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    ENGINE

FROM information_schema.TABLES

WHERE TABLE_SCHEMA IN (
    'waste_management',
    'waste_management_restore_test'
)

AND TABLE_TYPE = 'BASE TABLE'

ORDER BY TABLE_NAME, TABLE_SCHEMA;


-- SECTION 6: VERIFY DATABASE CONSTRAINTS

SELECT
    TABLE_SCHEMA,
    CONSTRAINT_TYPE,
    COUNT(*) AS total_constraints

FROM information_schema.TABLE_CONSTRAINTS

WHERE TABLE_SCHEMA IN (
    'waste_management',
    'waste_management_restore_test'
)

GROUP BY
    TABLE_SCHEMA,
    CONSTRAINT_TYPE

ORDER BY
    TABLE_SCHEMA,
    CONSTRAINT_TYPE;

-- SECTION 7: VERIFY PRIMARY KEYS AND FOREIGN KEYS

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE

FROM information_schema.TABLE_CONSTRAINTS

WHERE TABLE_SCHEMA IN (
    'waste_management',
    'waste_management_restore_test'
)

AND CONSTRAINT_TYPE IN (
    'PRIMARY KEY',
    'FOREIGN KEY'
)

ORDER BY
    TABLE_SCHEMA,
    TABLE_NAME;

