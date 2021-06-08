# RLS threat model

## In scope

| Threat                                              | Mitigation                  |
|-----------------------------------------------------|-----------------------------|
| App-tier bug issues `SELECT * FROM Records`         | FILTER predicate            |
| Attacker forges `WHERE TenantId = '<other>'`        | FILTER predicate            |
| Attacker `INSERT … TenantId = '<other>'`            | BLOCK AFTER INSERT          |
| Attacker `UPDATE Records SET TenantId = '<other>'`  | BLOCK BEFORE UPDATE         |
| Cross-tenant cascade via FK on a different table    | RLS on each tenant-bearing  |
|                                                     | table independently         |
| Audit tamper                                        | audit.* tables append-only, |
|                                                     | no UPDATE/DELETE granted    |

## Out of scope (handled elsewhere)

- Cleartext credentials in env vars → Key Vault
- TLS termination → Azure SQL forces `Encrypt=yes`
- DDoS/connection storms → Azure SQL automatic resource gates
- Privilege escalation via `db_owner` → operational policy: humans
  never log in as `db_owner`; only deploys do, and they're audited.

## Verifying isolation

Run `sql/tests/test_rls_isolation.sql` and `test_cross_tenant_blocked.sql`
in CI on every deploy.
