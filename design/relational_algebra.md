# Relational Algebra

Waste Collection and Recycling Management System

The expressions below correspond to Q1–Q8 in `database/dml_operations.sql`. The relation and attribute names follow `database/schema.sql`.

## Notation

| Symbol | Meaning |
| --- | --- |
| σ | Selection |
| π | Projection |
| ρ | Rename (relation alias) |
| ⋈ | Inner theta join |
| ⟕ | Left outer join |
| − | Set difference |
| γ | Grouping and aggregation (extended relational algebra) |

Aliases: R = residents, E = employees, V = vehicles, W = waste_categories, Q = collection_requests, S = collection_schedules, C = collection_records, B = recycling_records. Each alias denotes the corresponding renamed relation. Qualified attributes identify their source.

Classical relational algebra uses sets and does not define ordering. SQL normally uses bags. Each output here either includes a unique identifier, is grouped by a key, or uses set difference on a key. SQL ORDER BY clauses only determine presentation order and are not included in the expressions.

## Q1. Pending collection requests

Find requests that have not yet been scheduled.

```text
π[Q.request_id, Q.resident_id, Q.pickup_address, Q.estimated_weight_kg]
  (σ[Q.status = 'Pending'](Q))
```

Expected: 5 rows.

## Q2. Available vehicles

List vehicles currently available for assignments.

```text
π[V.vehicle_id, V.registration_number, V.vehicle_type, V.capacity_kg]
  (σ[V.status = 'Available'](V))
```

Expected: 5 rows.

## Q3. Request details

Join each request with its resident and waste category.

```text
π[Q.request_id, R.full_name, W.category_name, Q.status]
  ((Q ⋈[Q.resident_id = R.resident_id] R)
      ⋈[Q.category_id = W.category_id] W)
```

Expected: 35 rows.

## Q4. Active collection schedules

Show scheduled or in-progress assignments with the assigned employee and vehicle.

```text
A = σ[S.status = 'Scheduled' ∨ S.status = 'In Progress'](S)

π[S.schedule_id, S.request_id, E.full_name, V.registration_number,
  S.scheduled_at, S.status]
  ((A ⋈[S.employee_id = E.employee_id] E)
      ⋈[S.vehicle_id = V.vehicle_id] V)
```

A retains the qualified S attributes. Expected: 5 rows.

## Q5. Collected weight by category

Count collection records and sum the actual weight for each waste category represented in those records.

```text
J = ((C ⋈[C.schedule_id = S.schedule_id] S)
        ⋈[S.request_id = Q.request_id] Q)
        ⋈[Q.category_id = W.category_id] W

G = γ[W.category_id, W.category_name;
      COUNT(*) → collections, SUM(C.actual_weight_kg) → collected_kg](J)

π[W.category_name, collections, collected_kg](G)
```

Expected: 8 rows. The primary and foreign keys ensure that each collection contributes once to this aggregation.

## Q6. Recycling summary for every collection

Include collections that do not yet have recycling records. Use a left outer join to retain these collections.

```text
J = C ⟕[C.collection_id = B.collection_id] B

G = γ[C.collection_id, C.actual_weight_kg;
      SUM(B.recycled_weight_kg) → raw_recycled_kg,
      COUNT(B.recycling_id) → batches](J)

π[C.collection_id, C.actual_weight_kg,
  COALESCE(raw_recycled_kg, 0) → recycled_kg, batches](G)
```

This expression uses extended projection and SQL-style null-aware aggregation. COUNT on the recycling key ignores nulls, so collections without a recycling record have zero batches; COALESCE converts their null sum to zero. Expected: 22 rows.

## Q7. Residents without an open request

A resident has an open request if at least one request is Pending or Scheduled (the request enum has no In Progress value).

```text
OpenIDs = ρ[resident_id ← Q.resident_id]
  (π[Q.resident_id](σ[Q.status = 'Pending' ∨ Q.status = 'Scheduled'](Q)))

AllIDs = ρ[resident_id ← R.resident_id](π[R.resident_id](R))

ClosedIDs = AllIDs − OpenIDs

π[R.resident_id, R.full_name]
  (R ⋈[R.resident_id = ClosedIDs.resident_id] ClosedIDs)
```

The projections are renamed to a common one-column heading before set difference. Expected: 10 rows.

## Q8. Multiple recycling batches

Find collections processed through more than one recycling record.

```text
G = γ[B.collection_id; COUNT(*) → batches,
      SUM(B.recycled_weight_kg) → recycled_kg](B)

σ[batches > 1](G)
```

Expected: 3 rows (collection IDs 1, 2 and 3).

## Verification

Expected counts refer to the original 155-record sample dataset. The SQL queries must be executed against MySQL to confirm them. DML changes in the demonstration are rolled back before Q1–Q8 run.
