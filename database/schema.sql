CREATE DATABASE waste_management;

USE waste_management;

CREATE TABLE residents (
    resident_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100),
    address VARCHAR(255) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    job_role VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL
) ENGINE = InnoDB;

CREATE TABLE vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_number VARCHAR(30) NOT NULL UNIQUE,
    vehicle_type VARCHAR(50) NOT NULL,
    capacity_kg DECIMAL(10,2) NOT NULL,
    status ENUM('Available', 'In Use', 'Maintenance')
        NOT NULL DEFAULT 'Available',
    CHECK (capacity_kg > 0)
) ENGINE = InnoDB;

CREATE TABLE waste_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    is_recyclable BOOLEAN NOT NULL,
    description VARCHAR(255),
    CHECK (is_recyclable IN (0, 1))
) ENGINE = InnoDB;