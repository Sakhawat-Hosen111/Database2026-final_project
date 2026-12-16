-- Sample data for waste management (155 records).
-- Run once after schema.sql on empty tables.
-- If any statement fails, stop execution and run ROLLBACK manually before retrying.
-- This plain SQL script does not contain an automatic error handler.
USE `waste_management`;

START TRANSACTION;

-- residents: 20 records
INSERT INTO `residents` (`resident_id`, `full_name`, `phone`, `email`, `address`) VALUES
  (1, 'Amina Rahman', '202-555-0101', 'amina.rahman@example.com', 'North Garden Block 1, Unit 101'),
  (2, 'Daniel Chen', '202-555-0102', 'daniel.chen@example.com', 'Lakeview Block 1, Unit 102'),
  (3, 'Maya Patel', '202-555-0103', 'maya.patel@example.com', 'East Market Block 1, Unit 103'),
  (4, 'Lucas Silva', '202-555-0104', 'lucas.silva@example.com', 'Riverside Block 1, Unit 104'),
  (5, 'Nora Ahmed', '202-555-0105', 'nora.ahmed@example.com', 'West Park Block 1, Unit 105'),
  (6, 'Ethan Wong', '202-555-0106', NULL, 'Hillcrest Block 1, Unit 106'),
  (7, 'Sara Malik', '202-555-0107', 'sara.malik@example.com', 'Greenfield Block 1, Unit 107'),
  (8, 'Oliver Kim', '202-555-0108', 'oliver.kim@example.com', 'South Gate Block 1, Unit 108'),
  (9, 'Leila Hassan', '202-555-0109', 'leila.hassan@example.com', 'Cedar Grove Block 1, Unit 109'),
  (10, 'Arjun Das', '202-555-0110', 'arjun.das@example.com', 'Maple Court Block 1, Unit 110'),
  (11, 'Sofia Reyes', '202-555-0111', 'sofia.reyes@example.com', 'North Garden Block 2, Unit 111'),
  (12, 'Hannah Lee', '202-555-0112', 'hannah.lee@example.com', 'Lakeview Block 2, Unit 112'),
  (13, 'Omar Ali', '202-555-0113', 'omar.ali@example.com', 'East Market Block 2, Unit 113'),
  (14, 'Grace Tan', '202-555-0114', NULL, 'Riverside Block 2, Unit 114'),
  (15, 'Ravi Kumar', '202-555-0115', 'ravi.kumar@example.com', 'West Park Block 2, Unit 115'),
  (16, 'Elena Garcia', '202-555-0116', 'elena.garcia@example.com', 'Hillcrest Block 2, Unit 116'),
  (17, 'Samira Khan', '202-555-0117', 'samira.khan@example.com', 'Greenfield Block 2, Unit 117'),
  (18, 'Noah Lim', '202-555-0118', 'noah.lim@example.com', 'South Gate Block 2, Unit 118'),
  (19, 'Isabella Park', '202-555-0119', NULL, 'Cedar Grove Block 2, Unit 119'),
  (20, 'Yusuf Karim', '202-555-0120', 'yusuf.karim@example.com', 'Maple Court Block 2, Unit 120');

-- employees: 10 records
INSERT INTO `employees` (`employee_id`, `full_name`, `phone`, `job_role`, `hire_date`) VALUES
  (1, 'Alex Morgan', '202-555-0131', 'Collection Driver', '2024-01-10'),
  (2, 'Mei Lin', '202-555-0132', 'Collection Driver', '2025-02-10'),
  (3, 'Farhan Chowdhury', '202-555-0133', 'Collection Driver', '2023-03-10'),
  (4, 'Priya Shah', '202-555-0134', 'Collection Worker', '2024-04-10'),
  (5, 'James Reed', '202-555-0135', 'Collection Worker', '2025-05-10'),
  (6, 'Lina Zhou', '202-555-0136', 'Collection Worker', '2023-06-10'),
  (7, 'Mina Park', '202-555-0137', 'Recycling Staff', '2024-07-10'),
  (8, 'David Cruz', '202-555-0138', 'Recycling Staff', '2025-08-10'),
  (9, 'Ibrahim Noor', '202-555-0139', 'Recycling Staff', '2023-09-10'),
  (10, 'Eva Santos', '202-555-0140', 'Administrator', '2024-10-10');

-- vehicles: 8 records
INSERT INTO `vehicles` (`vehicle_id`, `registration_number`, `vehicle_type`, `capacity_kg`, `status`) VALUES
  (1, 'DEMO-WM-001', 'Light Collection Van', 800, 'Available'),
  (2, 'DEMO-WM-002', 'Compactor Truck', 4500, 'Available'),
  (3, 'DEMO-WM-003', 'Flatbed Truck', 2200, 'Available'),
  (4, 'DEMO-WM-004', 'Box Truck', 1800, 'In Use'),
  (5, 'DEMO-WM-005', 'Light Collection Van', 900, 'Available'),
  (6, 'DEMO-WM-006', 'Compactor Truck', 5000, 'Available'),
  (7, 'DEMO-WM-007', 'Flatbed Truck', 2500, 'Maintenance'),
  (8, 'DEMO-WM-008', 'Box Truck', 1500, 'Maintenance');

-- waste_categories: 8 records
INSERT INTO `waste_categories` (`category_id`, `category_name`, `is_recyclable`, `description`) VALUES
  (1, 'Paper and Cardboard', 1, 'Dry paper, cartons and cardboard'),
  (2, 'Plastic', 1, 'Accepted clean plastic containers'),
  (3, 'Glass', 1, 'Glass bottles and jars'),
  (4, 'Metal', 1, 'Aluminum cans and scrap metal'),
  (5, 'Electronic Waste', 1, 'Small electronic items for specialist recycling'),
  (6, 'Food Waste', 0, 'Organic waste outside this material recycling workflow'),
  (7, 'Residual Waste', 0, 'Mixed non-recyclable household waste'),
  (8, 'Sanitary Waste', 0, 'Non-recyclable sanitary waste');

-- recycling_centers: 5 records
INSERT INTO `recycling_centers` (`center_id`, `center_name`, `location`, `daily_capacity_kg`, `contact_number`) VALUES
  (1, 'North Paper Recovery', 'North Garden Industrial Zone', 1800, '202-555-0161'),
  (2, 'East Materials Recovery', 'East Market Industrial Zone', 2400, '202-555-0162'),
  (3, 'Riverside Glass Recovery', 'Riverside Industrial Zone', 1500, '202-555-0163'),
  (4, 'West Metal Recovery', 'West Park Industrial Zone', 2600, '202-555-0164'),
  (5, 'South Electronics Recovery', 'South Gate Industrial Zone', 900, '202-555-0165');

-- collection_requests: 35 records
INSERT INTO `collection_requests` (`request_id`, `resident_id`, `category_id`, `request_date`, `pickup_address`, `estimated_weight_kg`, `status`) VALUES
  (1, 1, 1, '2026-11-30 07:00:00', 'North Garden Block 1, Unit 101', 21.50, 'Collected'),
  (2, 2, 2, '2026-11-30 10:00:00', 'Lakeview Block 1, Unit 102', 34.50, 'Collected'),
  (3, 3, 3, '2026-12-01 07:00:00', 'East Market Block 1, Unit 103', 47.50, 'Collected'),
  (4, 4, 4, '2026-12-01 10:00:00', 'Riverside Block 1, Unit 104', 60.50, 'Collected'),
  (5, 5, 5, '2026-12-02 07:00:00', 'West Park Block 1, Unit 105', 73.50, 'Collected'),
  (6, 6, 6, '2026-12-02 10:00:00', 'Hillcrest Block 1, Unit 106', 86.50, 'Collected'),
  (7, 7, 7, '2026-12-03 07:00:00', 'Greenfield Block 1, Unit 107', 14.50, 'Collected'),
  (8, 8, 8, '2026-12-03 10:00:00', 'South Gate Block 1, Unit 108', 27.50, 'Collected'),
  (9, 9, 1, '2026-12-04 07:00:00', 'Lakeview Community Collection Point', 40.50, 'Collected'),
  (10, 10, 2, '2026-12-04 10:00:00', 'Maple Court Block 1, Unit 110', 53.50, 'Collected'),
  (11, 11, 3, '2026-12-05 07:00:00', 'North Garden Block 2, Unit 111', 66.50, 'Collected'),
  (12, 12, 4, '2026-12-05 10:00:00', 'Lakeview Block 2, Unit 112', 79.50, 'Collected'),
  (13, 13, 5, '2026-12-06 07:00:00', 'East Market Block 2, Unit 113', 92.50, 'Collected'),
  (14, 14, 6, '2026-12-06 10:00:00', 'Riverside Block 2, Unit 114', 20.50, 'Collected'),
  (15, 15, 7, '2026-12-07 07:00:00', 'West Park Block 2, Unit 115', 33.50, 'Collected'),
  (16, 16, 8, '2026-12-07 10:00:00', 'Hillcrest Block 2, Unit 116', 46.50, 'Collected'),
  (17, 17, 1, '2026-12-08 07:00:00', 'Greenfield Block 2, Unit 117', 59.50, 'Collected'),
  (18, 18, 2, '2026-12-08 10:00:00', 'South Gate Block 2, Unit 118', 72.50, 'Collected'),
  (19, 19, 3, '2026-12-09 07:00:00', 'Cedar Grove Block 2, Unit 119', 85.50, 'Collected'),
  (20, 20, 4, '2026-12-09 10:00:00', 'Maple Court Block 2, Unit 120', 13.50, 'Collected'),
  (21, 1, 5, '2026-12-10 07:00:00', 'North Garden Block 1, Unit 101', 26.50, 'Collected'),
  (22, 2, 6, '2026-12-10 10:00:00', 'Lakeview Block 1, Unit 102', 39.50, 'Collected'),
  (23, 3, 7, '2026-12-12 14:00:00', 'East Market Block 1, Unit 103', 52.50, 'Scheduled'),
  (24, 4, 8, '2026-12-13 09:00:00', 'Greenfield Community Collection Point', 65.50, 'Scheduled'),
  (25, 5, 1, '2026-12-13 12:00:00', 'West Park Block 1, Unit 105', 78.50, 'Scheduled'),
  (26, 6, 2, '2026-12-14 09:00:00', 'Hillcrest Block 1, Unit 106', 91.50, 'Scheduled'),
  (27, 7, 3, '2026-12-14 12:00:00', 'Greenfield Block 1, Unit 107', 19.50, 'Scheduled'),
  (28, 8, 4, '2026-12-12 12:00:00', 'South Gate Block 1, Unit 108', 32.50, 'Pending'),
  (29, 9, 5, '2026-12-13 13:00:00', 'Cedar Grove Block 1, Unit 109', 45.50, 'Pending'),
  (30, 10, 6, '2026-12-14 08:00:00', 'Maple Court Block 1, Unit 110', 58.50, 'Pending'),
  (31, 11, 7, '2026-12-15 09:00:00', 'North Garden Block 2, Unit 111', 71.50, 'Pending'),
  (32, 12, 8, '2026-12-12 10:00:00', 'Lakeview Block 2, Unit 112', 84.50, 'Pending'),
  (33, 13, 1, '2026-12-13 11:00:00', 'East Market Block 2, Unit 113', 12.50, 'Cancelled'),
  (34, 14, 2, '2026-12-14 12:00:00', 'Riverside Block 2, Unit 114', 25.50, 'Cancelled'),
  (35, 15, 3, '2026-12-15 13:00:00', 'West Park Block 2, Unit 115', 38.50, 'Cancelled');

-- collection_schedules: 30 records
INSERT INTO `collection_schedules` (`schedule_id`, `request_id`, `employee_id`, `vehicle_id`, `scheduled_at`, `status`) VALUES
  (1, 1, 1, 1, '2026-12-01 09:00:00', 'Completed'),
  (2, 2, 2, 2, '2026-12-01 12:00:00', 'Completed'),
  (3, 3, 3, 3, '2026-12-02 09:00:00', 'Completed'),
  (4, 4, 4, 4, '2026-12-02 12:00:00', 'Completed'),
  (5, 5, 5, 5, '2026-12-03 09:00:00', 'Completed'),
  (6, 6, 6, 6, '2026-12-03 12:00:00', 'Completed'),
  (7, 7, 1, 1, '2026-12-04 09:00:00', 'Completed'),
  (8, 8, 2, 2, '2026-12-04 12:00:00', 'Completed'),
  (9, 9, 3, 3, '2026-12-05 09:00:00', 'Completed'),
  (10, 10, 4, 4, '2026-12-05 12:00:00', 'Completed'),
  (11, 11, 5, 5, '2026-12-06 09:00:00', 'Completed'),
  (12, 12, 6, 6, '2026-12-06 12:00:00', 'Completed'),
  (13, 13, 1, 1, '2026-12-07 09:00:00', 'Completed'),
  (14, 14, 2, 2, '2026-12-07 12:00:00', 'Completed'),
  (15, 15, 3, 3, '2026-12-08 09:00:00', 'Completed'),
  (16, 16, 4, 4, '2026-12-08 12:00:00', 'Completed'),
  (17, 17, 5, 5, '2026-12-09 09:00:00', 'Completed'),
  (18, 18, 6, 6, '2026-12-09 12:00:00', 'Completed'),
  (19, 19, 1, 1, '2026-12-10 09:00:00', 'Completed'),
  (20, 20, 2, 2, '2026-12-10 12:00:00', 'Completed'),
  (21, 21, 3, 3, '2026-12-11 09:00:00', 'Completed'),
  (22, 22, 4, 4, '2026-12-11 12:00:00', 'Completed'),
  (23, 23, 5, 4, '2026-12-15 14:00:00', 'In Progress'),
  (24, 24, 6, 1, '2026-12-16 09:00:00', 'Scheduled'),
  (25, 25, 1, 2, '2026-12-16 12:00:00', 'Scheduled'),
  (26, 26, 2, 3, '2026-12-17 09:00:00', 'Scheduled'),
  (27, 27, 3, 5, '2026-12-17 12:00:00', 'Scheduled'),
  (28, 23, 2, 2, '2026-12-14 10:00:00', 'Cancelled'),
  (29, 33, 3, 3, '2026-12-16 10:00:00', 'Cancelled'),
  (30, 34, 5, 5, '2026-12-17 13:00:00', 'Cancelled');

-- collection_records: 22 records
INSERT INTO `collection_records` (`collection_id`, `schedule_id`, `collected_at`, `actual_weight_kg`, `remarks`) VALUES
  (1, 1, '2026-12-01 09:36:00', 20.75, 'Pickup completed'),
  (2, 2, '2026-12-01 12:37:00', 34.75, 'Sorted at collection point'),
  (3, 3, '2026-12-02 09:38:00', 48.75, 'Collected and weighed'),
  (4, 4, '2026-12-02 12:39:00', 62.75, 'Pickup completed'),
  (5, 5, '2026-12-03 09:40:00', 71.75, 'Sorted at collection point'),
  (6, 6, '2026-12-03 12:41:00', 85.75, 'Collected and weighed'),
  (7, 7, '2026-12-04 09:42:00', 14.75, 'Pickup completed'),
  (8, 8, '2026-12-04 12:43:00', 28.75, 'Sorted at collection point'),
  (9, 9, '2026-12-05 09:44:00', 42.75, 'Collected and weighed'),
  (10, 10, '2026-12-05 12:45:00', 51.75, 'Pickup completed'),
  (11, 11, '2026-12-06 09:46:00', 65.75, 'Sorted at collection point'),
  (12, 12, '2026-12-06 12:47:00', 79.75, 'Collected and weighed'),
  (13, 13, '2026-12-07 09:48:00', 93.75, 'Pickup completed'),
  (14, 14, '2026-12-07 12:49:00', 22.75, 'Sorted at collection point'),
  (15, 15, '2026-12-08 09:50:00', 31.75, 'Collected and weighed'),
  (16, 16, '2026-12-08 12:51:00', 45.75, 'Pickup completed'),
  (17, 17, '2026-12-09 09:52:00', 59.75, 'Sorted at collection point'),
  (18, 18, '2026-12-09 12:53:00', 73.75, 'Collected and weighed'),
  (19, 19, '2026-12-10 09:54:00', 87.75, 'Pickup completed'),
  (20, 20, '2026-12-10 12:35:00', 11.75, 'Sorted at collection point'),
  (21, 21, '2026-12-11 09:36:00', 25.75, 'Collected and weighed'),
  (22, 22, '2026-12-11 12:37:00', 39.75, 'Pickup completed');

-- recycling_records: 17 records
INSERT INTO `recycling_records` (`recycling_id`, `collection_id`, `center_id`, `employee_id`, `recycling_date`, `recycled_weight_kg`, `remarks`) VALUES
  (1, 1, 1, 8, '2026-12-02', 8.30, 'First sorted batch'),
  (2, 1, 1, 9, '2026-12-03', 12.45, 'Second sorted batch'),
  (3, 2, 2, 9, '2026-12-02', 13.90, 'First sorted batch'),
  (4, 2, 2, 7, '2026-12-03', 15.64, 'Second sorted batch'),
  (5, 3, 3, 7, '2026-12-03', 19.50, 'First sorted batch'),
  (6, 3, 3, 8, '2026-12-04', 21.94, 'Second sorted batch'),
  (7, 4, 4, 8, '2026-12-03', 62.75, 'Full material recovery'),
  (8, 5, 5, 9, '2026-12-04', 53.81, 'Partial recovery after sorting'),
  (9, 9, 1, 7, '2026-12-06', 42.75, 'Full material recovery'),
  (10, 10, 2, 8, '2026-12-06', 38.81, 'Partial recovery after sorting'),
  (11, 11, 3, 9, '2026-12-07', 49.31, 'Partial recovery after sorting'),
  (12, 12, 4, 7, '2026-12-07', 59.81, 'Partial recovery after sorting'),
  (13, 13, 5, 8, '2026-12-08', 70.31, 'Partial recovery after sorting'),
  (14, 17, 1, 9, '2026-12-10', 59.75, 'Full material recovery'),
  (15, 18, 2, 7, '2026-12-10', 55.31, 'Partial recovery after sorting'),
  (16, 19, 3, 8, '2026-12-11', 65.81, 'Partial recovery after sorting'),
  (17, 20, 4, 9, '2026-12-11', 8.81, 'Partial recovery after sorting');

COMMIT;
