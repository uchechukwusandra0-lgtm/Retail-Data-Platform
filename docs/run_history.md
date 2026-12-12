# Run History & Failure Recovery

Logs are in logs/ locally and are git-ignored. They are NOT pushed to GitHub.
This file is the safe summary for grading.

How to Run:
- python src/main.py
- cd dbt_project
- dbt deps
- dbt seed
- dbt build
- dbt test

Successful Runs:
- Full load - 7 tables to staging - Success
- Incremental load - orders, order_items, payments using updated_at - Success, no duplicates
- dbt build - staging to marts - Success
- dbt test - Success

Errors We Hit and How We Fixed Them:

1. Discount Bug
Error: line_total was too low / negative
Fix: Changed (1 - discount_pct) to (1 - discount_pct / 100.0)

2. Duplicate Emails
Error: Duplicate customer emails
Fix: De-duplicated in stg_customers + added unique test

3. Order Total Mismatch - 1500 Shipping Fee
Error: orders.total_amount != sum(order_items)
Fix: Documented - total_amount is source truth, line_total is item truth

4. Could not translate host name
Fix: Switched to session pooler host, retried

5. Password authentication failed
Fix: Fixed username to learner_ro.<project-ref> in .env

6. Duplicate Rows on Re-run
Fix: Used INSERT ... ON CONFLICT + updated_at watermark

Failure Recovery Rule:
- Watermark only advances AFTER success
- Failed run re-reads same window, no data lost
- Idempotent loads = re-run never creates duplicates

## Git History (Auto from VS Code)
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | docs update
- 2026-12-08 | Remove ER diagram and table definitions from warehouse ERD
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | updated doc folder
- 2026-12-08 | Update architecture.png
- 2026-12-08 | Update warehouse_erd.md
- 2026-12-08 | Fix formatting issues in warehouse ERD documentation
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | updated doc ERD
- 2026-12-08 | Add SQL query for foreign key relationships
- 2026-12-08 | updated sql analysis queries
- 2026-12-07 | dbt build PASS=15 - fix profiles, schemas and column names
- 2026-12-07 | Made changes to file
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Fix extract to use shop schema, fixes empty extract result
- 2026-12-06 | Delete README.md
- 2026-12-06 | Initial commit: project structure
- 2026-12-06 | Initial commit: project structure
- 2026-11-28 | Fix typo in project description
- 2026-11-28 | Initial commit
## Git History (Auto from VS Code)
- 2026-12-12 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-12 | update erd
- 2026-12-12 | Add run history and failure recovery proof
- 2026-12-08 | Update README.md
- 2026-12-08 | Create README.md
- 2026-12-08 | Fix merge conflict in warehouse_erd.md
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | docs update
- 2026-12-08 | Remove ER diagram and table definitions from warehouse ERD
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | updated doc folder
- 2026-12-08 | Update architecture.png
- 2026-12-08 | Update warehouse_erd.md
- 2026-12-08 | Fix formatting issues in warehouse ERD documentation
- 2026-12-08 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-08 | updated doc ERD
- 2026-12-08 | Add SQL query for foreign key relationships
- 2026-12-08 | updated sql analysis queries
- 2026-12-07 | dbt build PASS=15 - fix profiles, schemas and column names
- 2026-12-07 | Made changes to file
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Merge branch 'main' of https://github.com/uchechukwusandra0-lgtm/Retail-Data-Platform
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Fix typo in project description
- 2026-12-07 | Fix extract to use shop schema, fixes empty extract result
- 2026-12-06 | Delete README.md
- 2026-12-06 | Initial commit: project structure
- 2026-12-06 | Initial commit: project structure
- 2026-11-28 | Fix typo in project description
- 2026-11-28 | Initial commit