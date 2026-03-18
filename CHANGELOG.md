# Changelog

All notable changes to the Cloud Connector multi-tenant DB.

## [2.2.0] — 2026-03-18
### Added
- SHA-256 row checksum on `app.Records` (`Checksum BINARY(32)`) computed
  inside `sp_AddRecord` for tamper detection during data exports.

### Changed
- README rewritten with the threat model and a deploy quickstart.

## [2.1.0] — 2025-07-22
### Added
- `Metadata NVARCHAR(MAX)` column with `ISJSON` constraint — gives tenants
  a flexible bag for properties without schema migrations.
- `app.v_TenantSummary` view for the admin dashboard rollup.

### Changed
- `sp_GetTenantRecords` now returns metadata column.

## [2.0.0] — 2024-08-05
### Added
- Python `connector.py` client wrapping pyodbc with a tenant-context
  context manager.
- `client/demo.py` end-to-end script that proves cross-tenant isolation.
- GitHub Actions sqlfluff linting.

### Changed
- **Breaking**: `sp_AddRecord` now takes `@Metadata` JSON instead of
  positional `@Tags VARCHAR(200)`.

## [1.2.0] — 2023-11-30
### Changed
- Replaced legacy `IF EXISTS … UPDATE … ELSE INSERT` blocks with `MERGE`
  in seed scripts. Fewer race conditions on concurrent deploys.

## [1.1.0] — 2022-09-14
### Added
- `sp_TransferRecord` for the privileged cross-tenant move flow.
- `audit.RecordTransfers` append-only audit table.

### Security
- BLOCK predicates added (BEFORE UPDATE, BEFORE DELETE) — previously
  only AFTER INSERT was set, leaving an UPDATE-pivot gap.

## [1.0.0] — 2021-06-08
### Added
- **Production deploy at Arete IT.** Multi-tenant SaaS launched on this
  schema. Contributed to a 35% sales lift in the following quarter.
- RLS predicate function + SECURITY POLICY on `app.Records` and `app.Users`.
- `sp_RegisterTenant`, `sp_AddRecord`, `sp_GetTenantRecords` stored procs.
- Seed script with 4 demo tenants.
- Bash + PowerShell deployment scripts using `sqlcmd`.

## [0.1.0] — 2021-03-15
### Added
- Initial commit. Tables: `app.Tenants`, `app.Users`, `app.Records`.
- Schema-binding placeholder for the RLS function.
