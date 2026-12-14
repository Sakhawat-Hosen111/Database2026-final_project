# Waste Collection and Recycling Management System

## 1. Requirements Analysis

The system manages waste collection requests, collection schedules, employees, vehicles, recycling centers and recycling activities.

### System Users

- Resident
- Administrator
- Collection Employee
- Recycling Staff

### Functional Requirements

1. Register residents and employees.
2. Manage different waste categories.
3. Record waste collection requests.
4. Schedule waste collection.
5. Assign employees and vehicles.
6. Record collected waste quantities.
7. Manage recycling centers.
8. Record recycling activities.
9. Analyze collection and recycling records.

### Non-Functional Requirements

- Data integrity
- Database security
- Transaction consistency
- Concurrency control
- Database recovery
- Query performance

## 2. System Definition

The system uses a MySQL database to manage waste collection and recycling activities, from receiving a collection request to recording the recycling results.

- **Input:** Resident details, waste categories, collection requests, employee details, vehicle information and waste quantities.
- **Processing:** Schedule waste collection, assign employees and vehicles, record collected waste and update recycling information.
- **Output:** Collection schedules, waste collection history, recycling records and summary results.

The project focuses on database design and implementation. Real-time GPS tracking, online payments and automatic vehicle routing are outside the project scope.

## 3. Entities and Attributes

PK = Primary Key, FK = Foreign Key.

| Entity | Purpose | Attributes |
| --- | --- | --- |
| residents | Stores resident information. | resident_id (PK), full_name, phone, email, address |
| employees | Stores employee details and job roles. | employee_id (PK), full_name, phone, job_role, hire_date |
| vehicles | Stores collection vehicle details. | vehicle_id (PK), registration_number, vehicle_type, capacity_kg, status |
| waste_categories | Stores different waste types. | category_id (PK), category_name, is_recyclable, description |
| collection_requests | Stores requests made by residents. | request_id (PK), resident_id (FK), category_id (FK), request_date, pickup_address, estimated_weight_kg, status |
| collection_schedules | Stores collection dates and assignments. | schedule_id (PK), request_id (FK), employee_id (FK), vehicle_id (FK), scheduled_at, status |
| collection_records | Stores actual waste collection details. | collection_id (PK), schedule_id (FK), collected_at, actual_weight_kg, remarks |
| recycling_centers | Stores recycling center details and capacity. | center_id (PK), center_name, location, daily_capacity_kg, contact_number |
| recycling_records | Stores waste recycling details. | recycling_id (PK), collection_id (FK), center_id (FK), employee_id (FK), recycling_date, recycled_weight_kg, remarks |

### Design Notes

- The resident address and pickup address may be different.
- Estimated weight and actual collected weight are stored separately because they may not be equal.
- Recycled weight is recorded separately because not all collected waste can be recycled. The total recycled weight for a collection must not exceed its actual collected weight.


## 4. Entity Relationships

| Parent Entity | Child Entity | Cardinality |
| --- | --- | --- |
| residents | collection_requests | 1:N |
| waste_categories | collection_requests | 1:N |
| collection_requests | collection_schedules | 1:N |
| employees | collection_schedules | 1:N |
| vehicles | collection_schedules | 1:N |
| collection_schedules | collection_records | 1:0..1 |
| collection_records | recycling_records | 1:N |
| recycling_centers | recycling_records | 1:N |
| employees | recycling_records | 1:N |

### Business Rules

- Each request belongs to one resident and one waste category.
- A request may be rescheduled if necessary.
- Only one active schedule is allowed per request.
- Each schedule has one assigned employee and vehicle.
- A schedule can have at most one collection record.
- A collection may be recycled in multiple batches.
- Total recycled weight cannot exceed collected weight.
- Non-recyclable waste cannot be recorded as recycled.
