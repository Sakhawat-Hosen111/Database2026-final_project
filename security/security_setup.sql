USE waste_management;

-- SECTION 1: CREATE DATABASE ROLES

CREATE ROLE IF NOT EXISTS
    'waste_admin_role'@'localhost',
    'collection_staff_role'@'localhost',
    'recycling_staff_role'@'localhost',
    'reporting_role'@'localhost';

-- SECTION 2: CREATE DATABASE USERS

CREATE USER IF NOT EXISTS
    'waste_admin'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS
    'collection_staff'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS
    'recycling_staff'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS
    'report_user'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;



-- SECTION 3: ADMINISTRATOR PRIVILEGES


-- Administrator requires full access to the
-- waste_management database.

GRANT ALL PRIVILEGES
ON waste_management.*
TO 'waste_admin_role'@'localhost';

-- SECTION 4: COLLECTION STAFF PRIVILEGES


GRANT SELECT ON waste_management.residents
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.employees
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.vehicles
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.waste_categories
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.collection_requests
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.collection_schedules
TO 'collection_staff_role'@'localhost';

GRANT SELECT ON waste_management.collection_records
TO 'collection_staff_role'@'localhost';


-- Allow staff to create collection schedules and collection records.

GRANT INSERT ON waste_management.collection_schedules
TO 'collection_staff_role'@'localhost';

GRANT INSERT ON waste_management.collection_records
TO 'collection_staff_role'@'localhost';

GRANT UPDATE (status)
ON waste_management.collection_requests
TO 'collection_staff_role'@'localhost';

GRANT UPDATE (status)
ON waste_management.collection_schedules
TO 'collection_staff_role'@'localhost';

GRANT UPDATE (status)
ON waste_management.vehicles
TO 'collection_staff_role'@'localhost';



-- SECTION 5: RECYCLING STAFF PRIVILEGES, Allow recycling staff to view relevant records.

GRANT SELECT ON waste_management.collection_records
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.collection_schedules
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.collection_requests
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.waste_categories
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.recycling_centers
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.employees
TO 'recycling_staff_role'@'localhost';

GRANT SELECT ON waste_management.recycling_records
TO 'recycling_staff_role'@'localhost';

GRANT INSERT ON waste_management.recycling_records
TO 'recycling_staff_role'@'localhost';

-- SECTION 6: REPORTING USER PRIVILEGES

GRANT SELECT
ON waste_management.*
TO 'reporting_role'@'localhost';

-- SECTION 7: ASSIGN ROLES TO USERS

GRANT 'waste_admin_role'@'localhost'
TO 'waste_admin'@'localhost';

GRANT 'collection_staff_role'@'localhost'
TO 'collection_staff'@'localhost';

GRANT 'recycling_staff_role'@'localhost'
TO 'recycling_staff'@'localhost';

GRANT 'reporting_role'@'localhost'
TO 'report_user'@'localhost';

-- SECTION 8: SET DEFAULT ROLES


SET DEFAULT ROLE 'waste_admin_role'@'localhost'
TO 'waste_admin'@'localhost';

SET DEFAULT ROLE 'collection_staff_role'@'localhost'
TO 'collection_staff'@'localhost';

SET DEFAULT ROLE 'recycling_staff_role'@'localhost'
TO 'recycling_staff'@'localhost';

SET DEFAULT ROLE 'reporting_role'@'localhost'
TO 'report_user'@'localhost';



-- SECTION 9: DEMONSTRATE GRANT AND REVOKE

-- Create a temporary demonstration role.This role is not assigned to any user.

CREATE ROLE IF NOT EXISTS
    'security_revoke_demo'@'localhost';


GRANT DELETE
ON waste_management.recycling_records
TO 'security_revoke_demo'@'localhost';


SHOW GRANTS FOR 'security_revoke_demo'@'localhost';


REVOKE DELETE
ON waste_management.recycling_records
FROM 'security_revoke_demo'@'localhost';


SHOW GRANTS FOR 'security_revoke_demo'@'localhost';


DROP ROLE 'security_revoke_demo'@'localhost';



SHOW GRANTS FOR 'waste_admin'@'localhost';

SHOW GRANTS FOR 'collection_staff'@'localhost';

SHOW GRANTS FOR 'recycling_staff'@'localhost';

SHOW GRANTS FOR 'report_user'@'localhost';
