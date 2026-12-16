# Normalization Verification

Waste Collection and Recycling Management System

## 1. Scope and assumptions

This review covers all nine relations in `database/schema.sql` using the entity definitions and business rules in `design/database_design.md`. Normal forms are evaluated against functional dependencies (FDs), not merely the presence of primary keys or the current sample data.

A candidate key is a minimal set of attributes that uniquely determines a row. Primary keys and NOT NULL UNIQUE keys establish the candidate keys listed below. The analysis assumes there are no additional semantic FDs beyond those supported by the schema and documented business rules. For example, names and addresses are not assumed unique, and a vehicle type is not assumed to determine its capacity. Sample data alone cannot prove that a dependency holds for all valid database states.

## 2. Candidate keys and functional dependencies

`X → Y` means that X functionally determines Y. In the table, each listed candidate key determines all other attributes of its relation. The FDs shown are sufficient to describe the key-based dependencies under the stated assumptions; trivial and implied dependencies are omitted.

| Relation | Candidate keys | Key-based functional dependencies |
| --- | --- | --- |
| residents | resident_id; phone | resident_id → full_name, phone, email, address; phone → resident_id |
| employees | employee_id; phone | employee_id → full_name, phone, job_role, hire_date; phone → employee_id |
| vehicles | vehicle_id; registration_number | vehicle_id → registration_number, vehicle_type, capacity_kg, status; registration_number → vehicle_id |
| waste_categories | category_id; category_name | category_id → category_name, is_recyclable, description; category_name → category_id |
| recycling_centers | center_id | center_id → center_name, location, daily_capacity_kg, contact_number |
| collection_requests | request_id | request_id → resident_id, category_id, request_date, pickup_address, estimated_weight_kg, status |
| collection_schedules | schedule_id | schedule_id → request_id, employee_id, vehicle_id, scheduled_at, status |
| collection_records | collection_id; schedule_id | collection_id → schedule_id, collected_at, actual_weight_kg, remarks; schedule_id → collection_id |
| recycling_records | recycling_id | recycling_id → collection_id, center_id, employee_id, recycling_date, recycled_weight_kg, remarks |

The alternate keys in the first four relations and in collection_records are non-null and unique. Resident email, recycling center name, center contact number and other non-key attributes are not declared unique. A collection request can have multiple historical schedules, and a collection can have multiple recycling batches; their foreign keys are therefore not assumed to be candidate keys.

## 3. First Normal Form (1NF)

Each relation contains scalar attributes with a single value per row and column in the intended application domain. There are no repeating columns or embedded lists of schedules or recycling batches. Multiple schedules and batches are represented as separate rows in their own relations. Address and remarks are treated as single descriptive values; nullable email and remarks are optional fields, not repeating groups.

Result: all nine relations satisfy 1NF under the defined domains.

## 4. Second Normal Form (2NF)

A relation in 1NF satisfies 2NF when no non-prime attribute depends on a proper subset of a candidate key. All documented candidate keys are single attributes. Consequently, no partial dependency on a composite candidate key exists under the stated FDs.

Result: all nine relations satisfy 2NF.

## 5. Third Normal Form (3NF)

For every nontrivial FD X → A, either X is a superkey or A is a prime attribute. The listed FDs have candidate keys as determinants. Entity-specific details are stored separately instead of copied into operational tables:

- Resident contact details are kept in residents, not collection_requests. A pickup address is a request-specific value and may differ from the resident address.
- Employee and vehicle details are stored in employees and vehicles rather than collection_schedules.
- Waste category names and recyclability are stored in waste_categories rather than collection_requests.
- Recycling center details are stored in recycling_centers rather than recycling_records.
- Estimated, actual and recycled weights describe different events and are not redundant copies of one attribute.

The dependencies among alternate keys do not violate 3NF because those keys are themselves superkeys. Under the stated FDs, no non-key determinant creates a transitive dependency on a non-prime attribute within a relation.

Result: all nine relations satisfy 3NF.

## 6. Boyce–Codd Normal Form (BCNF)

A relation is in BCNF if, for every nontrivial FD X → Y, X is a superkey. Each determinant in the key-based FD set is a candidate key. All implied nontrivial FDs also have superkey determinants under this FD model. Therefore, all nine relations satisfy BCNF under the stated assumptions.

| Relation | 1NF | 2NF | 3NF | BCNF |
| --- | --- | --- | --- | --- |
| residents | Yes | Yes | Yes | Yes |
| employees | Yes | Yes | Yes | Yes |
| vehicles | Yes | Yes | Yes | Yes |
| waste_categories | Yes | Yes | Yes | Yes |
| recycling_centers | Yes | Yes | Yes | Yes |
| collection_requests | Yes | Yes | Yes | Yes |
| collection_schedules | Yes | Yes | Yes | Yes |
| collection_records | Yes | Yes | Yes | Yes |
| recycling_records | Yes | Yes | Yes | Yes |

## 7. Decomposition and anomaly prevention

The design separates residents, requests, schedules, collections and recycling batches. For example, if a request-detail relation combined request attributes with resident contact data, it would have the dependencies request_id → resident_id and resident_id → resident details. Because a resident may have many requests, storing resident details in that combined relation would cause redundancy and update anomalies. Separating residents and collection_requests removes the transitive dependency. The shared resident_id is a key in residents, so this illustrative binary decomposition is lossless for the stated FDs and preserves these dependencies.

Similarly, storing vehicle details separately prevents repeated vehicle capacity updates. Separate recycling records permit multiple batches without adding repeating columns to collection_records. These examples explain the current design; they do not claim a formal decomposition proof for an unspecified original universal relation.

## 8. Business rules beyond normalization

Normalization does not automatically enforce all operational rules. The current schema enforces primary keys, foreign keys, unique constraints, positive weight/capacity checks and valid enum values. The unique schedule_id in collection_records prevents multiple collection records for a schedule.

The documented rules limiting active schedules to one per request, preventing recycling of non-recyclable waste and limiting total recycled weight to actual collected weight require additional cross-row or cross-table enforcement. Request and schedule status consistency, chronological consistency and operational capacity limits likewise need validation or coordinated application/transaction logic. These rules are not unconditional functional dependencies that invalidate BCNF in the FD model above.

The submitted files do not include the SQL statements or execution output for the six validation checks, so this document does not claim a verified zero-violation result. Before final submission, run and retain evidence for the relevant business-rule checks. Even if the current sample data passes those checks, a finite dataset does not prove that all future writes will satisfy the rules. No schema changes are proposed in this verification.

## 9. Conclusion

The existing nine-table design is in BCNF with respect to the stated functional dependencies. No further normalization-based decomposition is necessary under these assumptions. Additional business dependencies, if identified by the group, must be reviewed before making an unconditional claim about BCNF.
