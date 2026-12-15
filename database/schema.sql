CREATE DATABASE IF NOT EXISTS `waste_management`;

USE `waste_management`;

SET FOREIGN_KEY_CHECKS = 0;

-- Table structure for table `collection_records`

DROP TABLE IF EXISTS `collection_records`;

CREATE TABLE `collection_records` (
  `collection_id` int NOT NULL AUTO_INCREMENT,
  `schedule_id` int NOT NULL,
  `collected_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actual_weight_kg` decimal(10,2) NOT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`collection_id`),
  UNIQUE KEY `schedule_id` (`schedule_id`),
  CONSTRAINT `collection_records_ibfk_1` FOREIGN KEY (`schedule_id`) REFERENCES `collection_schedules` (`schedule_id`),
  CONSTRAINT `collection_records_chk_1` CHECK ((`actual_weight_kg` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- Table structure for table `collection_requests`

DROP TABLE IF EXISTS `collection_requests`;

CREATE TABLE `collection_requests` (
  `request_id` int NOT NULL AUTO_INCREMENT,
  `resident_id` int NOT NULL,
  `category_id` int NOT NULL,
  `request_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `pickup_address` varchar(255) NOT NULL,
  `estimated_weight_kg` decimal(10,2) NOT NULL,
  `status` enum('Pending','Scheduled','Collected','Cancelled') NOT NULL DEFAULT 'Pending',
  PRIMARY KEY (`request_id`),
  KEY `resident_id` (`resident_id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `collection_requests_ibfk_1` FOREIGN KEY (`resident_id`) REFERENCES `residents` (`resident_id`),
  CONSTRAINT `collection_requests_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `waste_categories` (`category_id`),
  CONSTRAINT `collection_requests_chk_1` CHECK ((`estimated_weight_kg` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `collection_schedules`

DROP TABLE IF EXISTS `collection_schedules`;

CREATE TABLE `collection_schedules` (
  `schedule_id` int NOT NULL AUTO_INCREMENT,
  `request_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `vehicle_id` int NOT NULL,
  `scheduled_at` datetime NOT NULL,
  `status` enum('Scheduled','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
  PRIMARY KEY (`schedule_id`),
  KEY `request_id` (`request_id`),
  KEY `employee_id` (`employee_id`),
  KEY `vehicle_id` (`vehicle_id`),
  CONSTRAINT `collection_schedules_ibfk_1` FOREIGN KEY (`request_id`) REFERENCES `collection_requests` (`request_id`),
  CONSTRAINT `collection_schedules_ibfk_2` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `collection_schedules_ibfk_3` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `employees`


DROP TABLE IF EXISTS `employees`;
CREATE TABLE `employees` (
  `employee_id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `job_role` varchar(50) NOT NULL,
  `hire_date` date NOT NULL,
  PRIMARY KEY (`employee_id`),
  UNIQUE KEY `phone` (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `recycling_centers`

DROP TABLE IF EXISTS `recycling_centers`;
CREATE TABLE `recycling_centers` (
  `center_id` int NOT NULL AUTO_INCREMENT,
  `center_name` varchar(100) NOT NULL,
  `location` varchar(255) NOT NULL,
  `daily_capacity_kg` decimal(10,2) NOT NULL,
  `contact_number` varchar(20) NOT NULL,
  PRIMARY KEY (`center_id`),
  CONSTRAINT `recycling_centers_chk_1` CHECK ((`daily_capacity_kg` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `recycling_records`

DROP TABLE IF EXISTS `recycling_records`;

CREATE TABLE `recycling_records` (
  `recycling_id` int NOT NULL AUTO_INCREMENT,
  `collection_id` int NOT NULL,
  `center_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `recycling_date` date NOT NULL,
  `recycled_weight_kg` decimal(10,2) NOT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`recycling_id`),
  KEY `collection_id` (`collection_id`),
  KEY `center_id` (`center_id`),
  KEY `employee_id` (`employee_id`),
  CONSTRAINT `recycling_records_ibfk_1` FOREIGN KEY (`collection_id`) REFERENCES `collection_records` (`collection_id`),
  CONSTRAINT `recycling_records_ibfk_2` FOREIGN KEY (`center_id`) REFERENCES `recycling_centers` (`center_id`),
  CONSTRAINT `recycling_records_ibfk_3` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `recycling_records_chk_1` CHECK ((`recycled_weight_kg` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `residents`

DROP TABLE IF EXISTS `residents`;

CREATE TABLE `residents` (
  `resident_id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` varchar(255) NOT NULL,
  PRIMARY KEY (`resident_id`),
  UNIQUE KEY `phone` (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `vehicles`


DROP TABLE IF EXISTS `vehicles`;

CREATE TABLE `vehicles` (
  `vehicle_id` int NOT NULL AUTO_INCREMENT,
  `registration_number` varchar(30) NOT NULL,
  `vehicle_type` varchar(50) NOT NULL,
  `capacity_kg` decimal(10,2) NOT NULL,
  `status` enum('Available','In Use','Maintenance') NOT NULL DEFAULT 'Available',
  PRIMARY KEY (`vehicle_id`),
  UNIQUE KEY `registration_number` (`registration_number`),
  CONSTRAINT `vehicles_chk_1` CHECK ((`capacity_kg` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Table structure for table `waste_categories`

DROP TABLE IF EXISTS `waste_categories`;

CREATE TABLE `waste_categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(50) NOT NULL,
  `is_recyclable` tinyint(1) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `category_name` (`category_name`),
  CONSTRAINT `waste_categories_chk_1` CHECK ((`is_recyclable` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS = 1;