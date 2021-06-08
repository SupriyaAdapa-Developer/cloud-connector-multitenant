# Architecture

## Goals

A single Azure SQL database serves many tenants.  Each tenant only ever sees
their own rows, even when a buggy app issues a `SELECT *` without a
`WHERE TenantId =` filter.  This is enforced **inside the database** so a
compromised app server cannot leak data across tenants.

## Layers

```
┌──────────────────────────────────────────────────────────────────┐
│ App tier                                                         │
│  • acquires a SQL connection                                     │
│  • EXEC sp_set_session_context @key='TenantId', @value=<guid>    │
└────────────────────────────────┬─────────────────────────────────┘
                                 │
┌────────────────────────────────▼─────────────────────────────────┐
│ Azure SQL                                                        │
│  • SECURITY POLICY sec.TenantIsolation                           │
│      FILTER + BLOCK predicates on app.Records, app.Users         │
│  • Predicate fn sec.fn_TenantPredicate(@TenantId)                │
│      reads SUSER_SNAME() / SESSION_CONTEXT('TenantId')           │
│  • Stored procedures expose only safe operations                 │
└──────────────────────────────────────────────────────────────────┘
```

## How RLS is enforced

`sec.fn_TenantPredicate` is bound as both a FILTER and BLOCK predicate.

* **FILTER** — every `SELECT`, `UPDATE`, `DELETE` invisibly appends the
  predicate to its `WHERE`. Rows that don't match are simply absent.
* **BLOCK BEFORE UPDATE / AFTER INSERT** — protects against an attacker
  changing `TenantId` to move a row out of their tenant or inserting one
  into someone else's.

## Trust boundary

The **app tier sets `SESSION_CONTEXT('TenantId')` and never lets user input
reach that call.** That's the one rule. The DB does the rest.
